-- Server half: listens to chat, asks the helper program (live/bridge.py on the host's computer), carries out orders,
-- runs votes and hands updates to everyone. Works without the helper too, just with less wit.
--
-- io (from modmain): Tell(player, kind, ...), TellShards(kind, ...), config
local json = require "json"
local Patch = require "live/patch"
local Actions = require "live/actions"
local Talk = require "live/talk"

local POLL, HELPER_SILENT, REQUEST_TIMEOUT = 1, 12, 8
local VOTE_TIME = 40
local FAVOUR_WAIT = 240         -- seconds between favours for the same player
local CHUNK, CHUNKS_AT_ONCE = 900, 4
local READY_WAIT = 25           -- after "go", don't wait longer than this for a slow connection
local SAVE_AT, RESET_AT = 3, 7  -- seconds after everyone has the update

local THINKING = { "Hm. Let me think.", "One moment, pal.", "Now that is a question.", "Patience. I'm checking my notes." }

local S = { chats = {}, results = {}, favour = {}, has = {}, sending = {}, lastorder = 0, lastreply = -1000 }

-- Players ----------------------------------------------------------------------------------------

local function Find(name)
    if name == nil then return nil end
    local want = string.lower(tostring(name))
    local partly
    for _, p in ipairs(AllPlayers) do
        local n = string.lower(p:GetDisplayName())
        if n == want then return p end
        if partly == nil and #want >= 3 and string.find(n, want, 1, true) == 1 then partly = p end
    end
    return partly
end
local function ByUser(userid)
    for _, p in ipairs(AllPlayers) do if p.userid == userid then return p end end
end
local function IsAdmin(player)
    if player == ThePlayer then return true end
    local c = TheNet:GetClientTableForUser(player.userid)
    return c ~= nil and c.admin == true
end

local function Say(player, text) -- through the guide's Maxwell when that mod is on
    local guide = rawget(_G, "LookoutGuide")
    if guide ~= nil then guide.Say(player, text) else S.io.Tell(player, "line", text) end
end
function S.SayHere(text) for _, p in ipairs(AllPlayers) do Say(p, text) end end
function S.SayAll(text) S.SayHere(text); S.io.TellShards("say", text) end

local function Percent(component) return component ~= nil and math.floor(component:GetPercent() * 100 + .5) or nil end

local function Describe(p)
    local items, n = {}, 0
    if p.components.inventory ~= nil then
        p.components.inventory:ForEachItem(function(item)
            if items[item.prefab] == nil then n = n + 1 end
            if n <= 25 then items[item.prefab] = (items[item.prefab] or 0) + (item.components.stackable ~= nil and item.components.stackable:StackSize() or 1) end
        end)
    end
    local enemies = {}
    local x, y, z = p.Transform:GetWorldPosition()
    for _, e in ipairs(TheSim:FindEntities(x, y, z, 20, { "_combat" }, { "player", "INLIMBO" }, { "monster", "hostile", "epic" })) do
        enemies[e.prefab] = (enemies[e.prefab] or 0) + 1
    end
    return {
        name = p:GetDisplayName(), character = p.prefab, admin = IsAdmin(p), ghost = p:HasTag("playerghost"),
        health = Percent(p.components.health), hunger = Percent(p.components.hunger), sanity = Percent(p.components.sanity),
        temperature = p.components.temperature ~= nil and math.floor(p.components.temperature:GetCurrent()) or nil,
        items = items, enemies = enemies,
    }
end

-- The names the guide's own conditions use (see scripts/guide/brain.lua in the main mod).
local function Snapshot(d)
    local w = TheWorld.state
    return {
        t = 0, day = w.cycles + 1, phase = w.phase, dayfrac = w.time, season = w.season, daysleft = w.remainingdaysinseason,
        cave = TheWorld:HasTag("cave"), raining = w.israining, fullmoon = w.isfullmoon, ghost = d.ghost, character = d.character, friends = #AllPlayers - 1,
        hunger = (d.hunger or 100) / 100, health = d.ghost and 1 or (d.health or 100) / 100, sanity = (d.sanity or 100) / 100,
        temp = d.temperature or 30, moisture = 0, hits = 0, freeslots = 1, indark = w.phase == "night" and w.cycles < 3,
    }
end

-- Pages of the guide that fit the question, best first (nothing if the guide mod is off).
local function Notes(question, d)
    if S.db == nil then
        local ok, DB = pcall(require, "guide/db")
        S.db = ok and DB.New(STRINGS.NAMES) or false
    end
    return S.db and S.db:Ask(question, Snapshot(d), 4) or {}
end

-- Votes ------------------------------------------------------------------------------------------
-- vote: { question, onyes = fn, votes = {userid = bool} }. Lives on the main shard; the caves pass their votes on.

function S.StartVote(question, onyes)
    if S.vote ~= nil then return false end
    local vote = { question = question, onyes = onyes, votes = {} }
    S.vote = vote
    S.SayAll(question.." Say yes or no in the chat.")
    TheNet:Announce(question.." (yes / no)")
    TheWorld:DoTaskInTime(VOTE_TIME, function() S.EndVote(vote) end)
    return true
end

function S.EndVote(vote)
    if S.vote ~= vote then return end
    S.vote = nil
    local yes, no = 0, 0
    for _, v in pairs(vote.votes) do if v then yes = yes + 1 else no = no + 1 end end
    TheNet:Announce("Yes "..yes..", no "..no..".")
    if yes > no then vote.onyes() else S.SayAll(yes + no == 0 and "Nobody? How brave." or "Cowards. Very well.") end
end

function S.CastVote(userid, value)
    if not TheWorld.ismastershard then S.io.TellMaster("vote", userid, value) return end
    if S.vote == nil then return end
    S.vote.votes[userid] = value
    local voters, cast = 0, 0
    for _, c in ipairs(TheNet:GetClientTable() or {}) do
        if c.performance == nil or TheNet:GetServerIsClientHosted() then voters = voters + 1 end -- a dedicated server lists itself
    end
    for _ in pairs(S.vote.votes) do cast = cast + 1 end
    if cast >= voters and voters > 0 then S.EndVote(S.vote) end
end

-- Something fitting from Claude, or a random event when the helper isn't there.
local FALLBACK = {
    { { ["do"] = "spawn", who = "everyone", prefab = "butterfly", count = 4 } },
    { { ["do"] = "spawn", who = "everyone", prefab = "hound", count = 2, distance = 20 } },
    { { ["do"] = "give", who = "everyone", prefab = "goldnugget", count = 3 }, { ["do"] = "spawn", who = "everyone", prefab = "spider", count = 3, distance = 14 } },
    { { ["do"] = "rain", on = true }, { ["do"] = "give", who = "everyone", prefab = "umbrella", count = 1 } },
}
function S.SomethingFun()
    S.SayAll("Oh, splendid. Hold still.")
    if S.HelperAlive() and S.thinksfor ~= nil then S.visit = true return end
    local challenge = rawget(_G, "SurajsChallenge")
    local ids = {}
    for id in pairs(challenge ~= nil and challenge.events or {}) do table.insert(ids, id) end
    if #ids > 0 and #AllPlayers > 0 then
        S.Pass({ actions = { { ["do"] = "event", id = ids[math.random(#ids)], who = AllPlayers[math.random(#AllPlayers)]:GetDisplayName() } } }, true)
    else
        S.Pass({ actions = FALLBACK[math.random(#FALLBACK)] }, true)
    end
end

-- Every so many days he offers to do something. Remembers the day across reloads.
local function GameMaster()
    local every, day = S.io.config.gm_days, TheWorld.state.cycles + 1
    if every == 0 or day % every ~= 0 or TheWorld.state.phase ~= "day" or #AllPlayers == 0 or S.gmday == day then return end
    S.gmday = day
    local key = tostring(TheNet:GetSessionIdentifier()).."|"..day
    local last
    TheSim:GetPersistentString("claude_live_gm", function(ok, str) last = ok and str or nil end)
    if last == key then return end
    TheSim:SetPersistentString("claude_live_gm", key, false)
    S.StartVote("Day "..day..". Shall I do something interesting?", S.SomethingFun)
end

-- Orders -----------------------------------------------------------------------------------------
-- order: { id=, actions = {...}, host = bool, asker = userid or nil }

function S.Order(order, host)
    local asker = order.asker ~= nil and ByUser(order.asker) or nil
    local wait = false
    for _, a in ipairs(order.actions or {}) do
        local ok, why
        if a["do"] == "say" then
            if a.who == nil or a.who == "everyone" then S.SayHere(a.text) -- every shard gets the order, so each only tells its own
            else local p = a.who == "asker" and asker or Find(a.who); if p ~= nil then Say(p, a.text) end end
            ok = true
        elseif a["do"] == "vote" then
            if TheWorld.ismastershard then
                ok = S.StartVote(tostring(a.question), function()
                    if a.yes ~= nil then S.Pass({ actions = a.yes }, host) else S.SomethingFun() end
                end)
                why = "a vote is already running"
            end
        elseif not host and asker ~= nil and (S.favour[order.asker] or -1000) > GetTime() - FAVOUR_WAIT and not wait then
            Say(asker, "One favour at a time. Ask me again in a few minutes.")
            table.insert(S.results, { order = order.id, ok = false, what = a["do"], why = "asked too often" })
            break
        else
            ok, why = Actions.Run(a, host, asker, Find)
            if ok and not host then wait = true end
        end
        if ok ~= nil then
            table.insert(S.results, { order = order.id, ok = ok == true, what = a["do"], why = why })
            if not ok then
                print("[Claude Live] "..tostring(a["do"])..": "..tostring(why))
                if asker ~= nil then Say(asker, "That didn't work: "..tostring(why)..".") end
            end
        end
    end
    if wait and order.asker ~= nil then S.favour[order.asker] = GetTime() end
end

-- Same order on every shard (used when no helper hands it out).
function S.Pass(order, host)
    S.Order(order, host)
    S.io.TellShards("order", json.encode_compliant(order), host == true)
end

-- Chat -------------------------------------------------------------------------------------------

function S.OnChat(userid, message)
    local player = ByUser(userid)
    if player == nil then return end -- someone on the other shard
    local vote = Talk.Vote(message)
    if vote ~= nil then S.CastVote(userid, vote) return end
    local question = Talk.Question(message)
    if question == nil then return end
    if question == "" then Say(player, "Yes? Ask me something.") return end

    local request = Talk.Request(question)
    local allowed = S.io.config.who_acts == "everyone" or IsAdmin(player)
    if request ~= nil and request["do"] == "update" then
        if IsAdmin(player) then S.Go() else Say(player, "Only the host may do that.") end
        return
    end
    local d = Describe(player)
    local notes = Notes(question, d)
    if S.CanThink(d.name) then
        table.insert(S.chats, { user = userid, name = d.name, text = question, notes = notes, may = allowed, id = userid..":"..math.floor(GetTime() * 1000) })
        Say(player, THINKING[math.random(#THINKING)])
    elseif request ~= nil and allowed and request["do"] == "vote" then
        if TheWorld.ismastershard then S.StartVote("Someone is bored. Shall I do something interesting?", S.SomethingFun)
        else S.io.TellMaster("bored") end
    elseif request ~= nil and allowed and request["do"] == "revive" then
        S.Order({ asker = userid, actions = { { ["do"] = "revive", who = request.who }, { ["do"] = "price" } } }, false)
    else
        Say(player, notes[1] ~= nil and notes[1].answer or "I have nothing on that. Ask about a creature, a food or a season.")
    end
end

-- Updates ----------------------------------------------------------------------------------------
-- target: { id=, str= (nil for the installed version), wire= (what is sent), note= }

local function Wire(str) -- smaller for the trip, if the engine can
    if str == nil then return "", "none" end
    local ok, zipped = pcall(function() return TheSim:ZipAndEncodeString(str) end)
    if ok and type(zipped) == "string" and #zipped < #str then
        local back, same = pcall(function() return TheSim:DecodeAndUnzipString(zipped) end)
        if back and same == str then return zipped, "zip" end
    end
    return str, "plain"
end

local function Send(player, target, rejoin)
    if player == ThePlayer then S.has[player.userid] = target.id return end -- same game, same files
    if target.wire == nil then target.wire, target.how = Wire(target.str) end
    S.sending[player.userid] = { target = target, at = 1, rejoin = rejoin }
    S.io.Tell(player, "begin", target.id, target.how, #target.wire)
end

local function SendMore()
    for userid, s in pairs(S.sending) do
        local player = ByUser(userid)
        if player == nil then S.sending[userid] = nil
        else
            for _ = 1, CHUNKS_AT_ONCE do
                if s.at > #s.target.wire then
                    S.io.Tell(player, "end", s.target.id, s.rejoin == true)
                    S.sending[userid] = nil
                    break
                end
                S.io.Tell(player, "part", s.target.id, s.at, string.sub(s.target.wire, s.at, s.at + CHUNK - 1))
                s.at = s.at + CHUNK
            end
        end
    end
end

local function Offer(target)
    S.next, S.has = target, {}
    for _, p in ipairs(AllPlayers) do
        Send(p, target)
        if IsAdmin(p) then S.io.Tell(p, "ready", target.id, target.note or "") end
    end
    if S.io.config.auto_update then S.Go() end
end

local function Fetch(info)
    if info.id == Patch.BASE then Offer({ id = info.id, note = info.note }) return end
    if S.fetching ~= nil then return end
    S.fetching = info.id
    S.io.Query("/pack?id="..info.id, nil, function(str)
        S.fetching = nil
        if str == nil then return end
        local pack, why = Patch.Check(str)
        if pack == nil or pack.id ~= info.id then
            S.refused = { id = info.id, why = why or "wrong update" }
            print("[Claude Live] Update refused: "..tostring(S.refused.why))
            for _, p in ipairs(AllPlayers) do if IsAdmin(p) then Say(p, "The new version has a mistake in it, so I left yours alone.") end end
        else
            Offer({ id = info.id, str = str, note = info.note })
        end
    end)
end

function S.OnUpdate(info) -- which version the helper wants us on
    if info == nil then return end
    local using = S.next ~= nil and S.next.id or Patch.Id()
    if info.id == using or (S.refused ~= nil and S.refused.id == info.id) then return end
    if Patch.IsBad(info.id) then S.refused = { id = info.id, why = "it crashed the game before" } return end
    Fetch(info)
end

local function EveryoneHasIt()
    for _, p in ipairs(AllPlayers) do if p ~= ThePlayer and S.has[p.userid] ~= S.next.id then return false end end
    return true
end

function S.Go() -- the host said yes, on whichever shard they are
    if S.next == nil then S.SayHere("There is nothing new to load.") return end
    S.wantgo = S.next.id
end

function S.Commit(id) -- every shard at once
    if S.next == nil or S.next.id ~= id or S.committed then return end
    S.committed = true
    for _, p in ipairs(AllPlayers) do S.io.Tell(p, "use", id) end
    Patch.Store(S.next.str, id)
    TheNet:Announce("New version. The world blinks in a moment, stay where you are.")
    if TheWorld.ismastershard then
        TheWorld:DoTaskInTime(SAVE_AT, function() TheWorld:PushEvent("ms_save") end)
        TheWorld:DoTaskInTime(RESET_AT, function() TheNet:SendWorldRollbackRequestToServer(0) end)
    end
end

function S.OnHello(player, id) -- a player arrived and says which version they run
    if player == ThePlayer then return end
    S.has[player.userid] = id
    if S.next ~= nil then Send(player, S.next)
    elseif id ~= Patch.Id() then Send(player, { id = Patch.Id(), str = Patch.Pack() }, true) end
end
function S.OnHave(player, id) S.has[player.userid] = id end

-- Talking to the helper --------------------------------------------------------------------------

function S.HelperAlive() return GetTimeReal() / 1000 - S.lastreply < HELPER_SILENT end

function S.CanThink(name) return S.HelperAlive() and (S.thinksfor == "everyone" or S.thinksfor == name) end

function S.OnReply(reply)
    S.thinksfor = reply.thinksfor -- "everyone", one player's name, or nil
    for _, order in ipairs(reply.orders or {}) do
        if order.id > S.lastorder then
            S.lastorder = order.id
            S.Order(order, order.host == true)
        end
    end
    if S.committed then return end
    S.OnUpdate(reply.update)
    if reply.go ~= nil then S.Commit(reply.go) end
end

local function Report()
    local players = {}
    for _, p in ipairs(AllPlayers) do table.insert(players, Describe(p)) end
    local ready = S.next ~= nil and EveryoneHasIt()
    if S.wantgo ~= nil then
        S.wentat = S.wentat or GetTime()
        ready = ready or GetTime() - S.wentat > READY_WAIT
    end
    local w = TheWorld.state
    return {
        shard = tostring(TheShard:GetShardId()), master = TheWorld.ismastershard == true, boot = S.boot, seen = S.lastorder,
        day = w.cycles + 1, season = w.season, phase = w.phase, daysleft = w.remainingdaysinseason, raining = w.israining == true, players = players,
        chats = S.chats, results = S.results, visit = S.visit == true,
        version = Patch.Id(), next = S.next ~= nil and S.next.id or nil, ready = ready, go = S.wantgo, refused = S.refused, bases = S.io.Bases(),
    }
end

local function Poll()
    local now = GetTimeReal() / 1000
    if S.asked ~= nil and now - S.asked < REQUEST_TIMEOUT then return end -- the answer may never come if nothing listens
    S.asked = now
    local sent = Report()
    local chats, results, visit = S.chats, S.results, S.visit
    S.chats, S.results, S.visit = {}, {}, nil
    S.io.Query("/tick", json.encode_compliant(sent), function(str)
        S.asked = nil
        local ok, reply = pcall(json.decode, str or "")
        if ok and type(reply) == "table" then
            S.lastreply = GetTimeReal() / 1000
            S.OnReply(reply)
        else -- not delivered: keep what we wanted to say for a moment
            S.visit = S.visit or visit
            for _, c in ipairs(chats) do
                local p = ByUser(c.user)
                if p ~= nil then Say(p, c.notes[1] ~= nil and c.notes[1].answer or "My mind wandered. Ask again.") end
            end
            if #S.results < 50 then for _, r in ipairs(results) do table.insert(S.results, r) end end
        end
    end)
end

function S.Start(io)
    S.io, S.boot = io, tostring(os.time()).."-"..math.random(1, 99999)
    TheWorld:DoPeriodicTask(POLL, function()
        Poll()
        if TheWorld.ismastershard then GameMaster() end
    end)
    TheWorld:DoPeriodicTask(.1, SendMore)
    TheWorld:DoTaskInTime(20, Patch.Confirm)
end

return S
