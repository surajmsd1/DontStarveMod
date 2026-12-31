-- Guide mode wiring (loaded from modmain with modimport, so it runs in the mod environment).
-- Server half: tells each client about inspecting, the dark, hounds and Pearl; relays finds to the party.
-- Client half: looks around twice a second, feeds guide/brain.lua, draws the narrator and the book.
local G = GLOBAL
local require = G.require
local NS = "LookoutGuide"

local DB = require "guide/db"
local function Setting(name, default) -- each player's own choice first, then the server's
    local v = GetModConfigData(name, true)
    if v == nil then v = GetModConfigData(name) end
    if v == nil then v = default end
    return v
end
local config = {
    key = Setting("guide_key", G.KEY_G),
    pace = Setting("guide_pace", "all"),
    side = Setting("guide_side", "left"),
    talk = Setting("guide_talk", "more"),
    font = Setting("guide_font", true),
    remember = Setting("guide_remember", true),
    enabled = Setting("guide_enabled", true),
}

-- Maxwell's handwriting (Kalam, see fonts/). An update sent while playing can't carry fonts, so check that they are installed.
local fonts
if config.font and not G.TheNet:IsDedicated() and G.kleifileexists(MODROOT.."fonts/kalam_bold.zip") then
    local files = { lookout_kalam = MODROOT.."fonts/kalam.zip", lookout_kalam_bold = MODROOT.."fonts/kalam_bold.zip" }
    Assets = Assets or {}
    for _, file in G.pairs(files) do table.insert(Assets, Asset("FONT", file)) end
    AddSimPostInit(function()
        for alias, file in G.pairs(files) do
            G.TheSim:UnloadFont(alias) -- left over from before a reload
            G.TheSim:LoadFont(file, alias)
            G.TheSim:SetupFontFallbacks(alias, G.DEFAULT_FALLBACK_TABLE_OUTLINE)
        end
    end)
    fonts = { title = "lookout_kalam_bold", text = "lookout_kalam" }
end

local db -- built once strings are final (other mods and translations may change names)
local function GetDB()
    if db == nil then db = DB.New(G.STRINGS.NAMES) end
    return db
end

-- Client half -------------------------------------------------------------------------------------

local guide -- everything the client keeps while a player is active

local function BuildFacts()
    local ok, scrapbook = G.pcall(require, "screens/redux/scrapbookdata")
    local cooking = require "cooking"
    return require("guide/facts").New({
        scrapbook = ok and scrapbook or {}, recipes = G.AllRecipes, names = G.STRINGS.NAMES,
        daylen = G.TUNING.TOTAL_DAY_TIME,
        cooktags = function(prefab) return cooking.ingredients[prefab] ~= nil and cooking.ingredients[prefab].tags or nil end,
    })
end

local function SaveName()
    local shard = G.TheWorld.net ~= nil and G.TheWorld.net.components.shardstate or nil
    local session = shard ~= nil and shard:GetMasterSessionId() or ""
    if session == nil or session == "" then session = G.TheNet:GetSessionIdentifier() or "unknown" end
    return "lookout_guide_"..session
end

local function Save()
    if not (config.remember and guide.save.dirty and guide.loaded) then return end
    guide.save.dirty = nil
    local ids = {}
    for id in G.pairs(guide.save.seen) do table.insert(ids, id) end
    G.TheSim:SetPersistentString(guide.savename, table.concat(ids, ","), false)
end

local function Load(g)
    g.savename = SaveName()
    if not config.remember then g.loaded = true return end
    G.TheSim:GetPersistentString(g.savename, function(ok, str)
        if ok and str ~= nil then
            for id in string.gmatch(str, "[^,]+") do g.save.seen[id] = true end
        end
        g.loaded = true
    end)
end

local function CraftingOpen()
    local hud = G.ThePlayer ~= nil and G.ThePlayer.HUD or nil
    return hud ~= nil and hud:IsCraftingOpen() == true
end

local function OtherPlayers() return math.max(0, #G.AllPlayers - 1) end

local keyname = string.upper(string.char(config.key))

local function ShowCard(card)
    if card == nil or guide.card == nil then return end
    local news, key
    if card.who ~= nil then
        local lines = guide.db.lines.party_lead
        news = string.format(lines[math.random(#lines)], card.who)
    elseif card.announce and OtherPlayers() > 0 then
        news = "You found it first. I told the others."
    end
    if card.inspect or (card.id ~= nil and not guide.toldkey) then
        guide.toldkey = true
        key = "Click my face or press "..keyname.." for more."
    end
    guide.card:Present(require("guide/page").Beats(card.lines, news, key), guide.brain.ends - G.GetTime())
    if card.announce then
        SendModRPCToServer(MOD_RPC[NS]["Share"], card.id)
    end
end

local function OpenBook(where)
    if guide == nil or not guide.loaded then return end
    if where == nil then
        local cur = guide.brain.current
        local id = cur ~= nil and cur.id or guide.lastid
        where = id ~= nil and { id = id } or { faq = "faq_now" }
    end
    guide.brain:Dismiss(G.GetTime())
    guide.card:Dismiss()
    G.TheFrontEnd:PushScreen(require("screens/guidescreen")(guide, where))
end

-- What a creature really is, as far as the player can tell.
local function TruePrefab(ent)
    if ent.prefab == "tentacle" and ent.AnimState ~= nil and ent.AnimState:IsCurrentAnimation("idle") then return nil end -- still under the mud
    if ent.prefab == "worm" and ent:HasTag("lure") then return "wormlight_plant" end
    if ent.prefab == "worm" and ent:HasTag("dirt") then return nil end
    if ent:HasTag("werepig") then return "werepig" end
    return ent.prefab
end

local SIGHT_RANGE = 18
local SIGHT_NOT = { "INLIMBO", "FX", "DECOR", "CLASSIFIED" }

local function Sights(player)
    local list = {}
    local function Held(item)
        if item ~= nil and item.prefab ~= nil then
            local id = guide.db:IdFor(item.prefab, guide.facts)
            if id ~= nil then table.insert(list, { id = id, dist = 0, held = true }) end
        end
    end
    local inv = player.replica.inventory
    local free = 0
    if inv ~= nil then
        local items = inv:GetItems()
        for slot = 1, inv:GetNumSlots() do
            if items[slot] ~= nil then Held(items[slot]) else free = free + 1 end
        end
        for _, slot in G.pairs(G.EQUIPSLOTS) do Held(inv:GetEquippedItem(slot)) end
        local bag = inv:GetOverflowContainer()
        if bag ~= nil then for _, item in G.pairs(bag:GetItems()) do Held(item) end end
        guide.freeslots, guide.backpack = free, bag ~= nil
    end
    local x, y, z = player.Transform:GetWorldPosition()
    for _, ent in ipairs(G.TheSim:FindEntities(x, y, z, SIGHT_RANGE, nil, SIGHT_NOT)) do
        if ent ~= player and ent.prefab ~= nil and guide.db.byprefab[ent.prefab] and ent.entity:IsVisible() and ent.entity:FrustumCheck() and G.CanEntitySeeTarget(player, ent) then
            local prefab = TruePrefab(ent)
            local id = prefab ~= nil and guide.db.byprefab[prefab] or nil
            if id then table.insert(list, { id = id, dist = math.sqrt(player:GetDistanceSqToInst(ent)) }) end
        end
    end
    return list
end

local tilenames
local function TileName(x, z)
    if tilenames == nil then
        tilenames = {}
        for name in G.pairs(guide.db.bytile) do
            if G.WORLD_TILES[name] ~= nil then tilenames[G.WORLD_TILES[name]] = name end
        end
    end
    return tilenames[G.TheWorld.Map:GetTileAtPoint(x, 0, z)]
end

local function Snapshot(player, now)
    local w, r = G.TheWorld.state, player.replica
    local x, _, z = player.Transform:GetWorldPosition()
    local roads = G.rawget(G, "RoadManager")
    local ghost = player:HasTag("playerghost")
    return {
        t = now - guide.started, day = w.cycles + 1, phase = w.phase, dayfrac = w.time, season = w.season, daysleft = w.remainingdaysinseason,
        cave = G.TheWorld:HasTag("cave"), raining = w.israining, fullmoon = w.isfullmoon,
        road = roads ~= nil and roads:IsOnRoad(x, 0, z), tile = TileName(x, z), boat = player:GetCurrentPlatform() ~= nil,
        ghost = ghost, character = player.prefab, friends = OtherPlayers(),
        indark = not ghost and player.LightWatcher ~= nil and not player.LightWatcher:IsInLight() and not G.CanEntitySeeInDark(player),
        hunger = r.hunger ~= nil and r.hunger:GetPercent() or 1, health = ghost and 1 or r.health ~= nil and r.health:GetPercent() or 1,
        sanity = r.sanity ~= nil and r.sanity:GetPercent() or 1, lunar = r.sanity ~= nil and r.sanity:IsLunacyMode(),
        temp = player:GetTemperature() or 30, moisture = player:GetMoisture() or 0,
        hits = guide.hits, freeslots = guide.freeslots, backpack = guide.backpack,
        hitbydark = guide.hitbydark, houndwarning = now < guide.houndsuntil, wormwarning = now < guide.wormsuntil,
    }
end

local function Tick(player)
    if guide == nil or not guide.loaded or not player:IsValid() or player.HUD == nil then return end
    guide.card:Avoid(CraftingOpen())
    if player:HasTag("scouting") then guide.card:Hide() return end -- never over the spyglass
    guide.card:Show()
    if player.HUD:HasInputFocus() then return end
    local now = G.GetTime()
    local ghost = player:HasTag("playerghost")
    local sights = Sights(player)
    local what, card = guide.brain:Update(now, Snapshot(player, now), ghost and {} or sights)
    if what == "show" then
        guide.lastid = card.id or guide.lastid
        ShowCard(card)
    elseif what == "hide" then
        guide.card:Dismiss()
    end
    if now - guide.lastsave > 5 then guide.lastsave = now; Save() end
end

local function StartGuide(player)
    if guide ~= nil or not config.enabled then return end
    local Brain = require "guide/brain"
    local save = { seen = {} }
    guide = {
        db = GetDB(), facts = BuildFacts(), save = save, config = config, pearl = nil, loaded = false,
        started = G.GetTime(), lastsave = 0, hits = 0, freeslots = 1, houndsuntil = 0, wormsuntil = 0,
        RequestPearl = function() SendModRPCToServer(MOD_RPC[NS]["Pearl"]) end,
    }
    guide.brain = Brain.New(guide.db, save, { pace = config.pace, talk = config.talk })
    guide.card = player.HUD:AddChild(require("widgets/guidecard")(function() OpenBook() end, config.side, "The little book ("..keyname..")", fonts))
    Load(guide)

    player:ListenForEvent("attacked", function()
        guide.hits = guide.hits + 1
        guide.brain:Hit(G.GetTime())
    end)
    player:DoPeriodicTask(.5, Tick)
    player:ListenForEvent("onremove", function() -- leaving, or changing character
        Save()
        guide = nil
    end)
end

AddPlayerPostInit(function(player)
    player:ListenForEvent("playeractivated", function(inst)
        if inst == G.ThePlayer then inst:DoTaskInTime(3, StartGuide) end
    end)
end)

if not G.TheNet:IsDedicated() then
    G.TheInput:AddKeyDownHandler(config.key, function()
        if guide ~= nil and G.ThePlayer ~= nil and G.ThePlayer.HUD ~= nil and not G.ThePlayer.HUD:HasInputFocus() then OpenBook() end
    end)
end

-- For the console: forget everything and start again.
G.rawset(G, "GuideReset", function()
    if guide ~= nil then
        for id in G.pairs(guide.save.seen) do guide.save.seen[id] = nil end
        guide.save.dirty = true
    end
end)

-- Messages from the server
local FromServer = {
    inspect = function(prefab)
        local id = guide.db:IdFor(prefab, guide.facts)
        local card = id ~= nil and guide.brain:Inspect(G.GetTime(), id) or nil
        guide.lastid = id or guide.lastid
        ShowCard(card)
    end,
    dark = function() guide.hitbydark = true end,
    hounds = function() guide.houndsuntil = G.GetTime() + 30 end,
    worms = function() guide.wormsuntil = G.GetTime() + 30 end,
    say = function(text) ShowCard(guide.brain:Say(G.GetTime(), text)) end,
    answer = function(text) ShowCard(guide.brain:Say(G.GetTime(), text, true)) end,
    pearl = function(str) guide.pearl = str end,
    found = function(id, who) guide.brain:Share(id, who, G.GetTime()) end,
}
local function Receive(kind, a, b)
    if guide ~= nil and FromServer[kind] ~= nil and type(a) ~= "table" then FromServer[kind](a, b)
    elseif kind == "answer" then G.ChatHistory:SendCommandResponse(a) end -- the narrator is off, but someone asked
end
AddClientModRPCHandler(NS, "Tell", Receive)

-- Server half -------------------------------------------------------------------------------------

local function Tell(player, kind, a, b)
    if player == G.ThePlayer then Receive(kind, a, b)
    elseif player.userid ~= nil and player.userid ~= "" then
        SendModRPCToClient(CLIENT_MOD_RPC[NS]["Tell"], player.userid, kind, a, b)
    end
end
local function TellAll(kind, a, b, except)
    for _, player in ipairs(G.AllPlayers) do
        if player ~= except then Tell(player, kind, a, b) end
    end
end

-- Other mods on the server can speak through him (Claude Live does)
G.rawset(G, "LookoutGuide", { Say = function(player, text) Tell(player, "answer", text) end })

local shared = {} -- finds already announced in this session

AddModRPCHandler(NS, "Share", function(player, id)
    if type(id) ~= "string" or shared[id] then return end
    local e = GetDB():Get(id)
    if e == nil or not e.party then return end
    shared[id] = true
    TellAll("found", id, player:GetDisplayName(), player)
end)

AddModRPCHandler(NS, "Pearl", function(player)
    local manager = G.TheWorld.components.messagebottlemanager
    local crab = manager ~= nil and manager:GetHermitCrab() or nil
    local levels = crab ~= nil and crab.components.friendlevels or nil
    if levels == nil then Tell(player, "pearl", "none") return end
    local done = {}
    for i, task in G.pairs(levels.friendlytasks) do
        if task.complete then table.insert(done, i) end
    end
    Tell(player, "pearl", tostring(levels.level).."|"..table.concat(done, ","))
end)

local lookat = G.ACTIONS.LOOKAT.fn
G.ACTIONS.LOOKAT.fn = function(act)
    local thing = act.target or act.invobject
    if act.doer ~= nil and act.doer:HasTag("player") and thing ~= nil and thing.prefab ~= nil then
        Tell(act.doer, "inspect", TruePrefab(thing) or thing.prefab)
    end
    return lookat(act)
end

AddPlayerPostInit(function(player)
    if not G.TheWorld.ismastersim then return end
    player:ListenForEvent("attackedbygrue", function() Tell(player, "dark") end)
    player:ListenForEvent("houndwarning", function(_, kind)
        Tell(player, kind ~= nil and kind >= G.HOUNDWARNINGTYPE.LVL1_WORM and "worms" or "hounds")
    end)
    local function Remark(event, lines)
        player:ListenForEvent(event, function()
            if G.rawget(G, "SurajsChallenge") ~= nil then return end -- its own narrator covers this
            local list = GetDB().lines[lines]
            TellAll("say", string.format(list[math.random(#list)], player:GetDisplayName()), nil, player)
        end)
    end
    Remark("death", "death")
    Remark("respawnfromghost", "revived")
end)
