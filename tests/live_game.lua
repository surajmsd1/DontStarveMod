-- Five pretend game programs (main world, caves, the host's game, two friends' games), each with its own memory and storage,
-- talking to the real live/bridge.py. Started by tests/live_test.py. The mod loader is the game's own code from main.lua.
local dir, port = arg[1], arg[2]            -- dir/mods = installed mods, dir/*.sh = things that happen to the git branch
local ROOT = (os.getenv("DST_SCRIPTS") or "/home/user/penguin0616/dst_gamescripts").."/"
local MODS = { "Live", "Toy", "Lookout" }   -- by priority
local checks = 0
local function Check(ok, what) checks = checks + 1 if not ok then error("FAILED: "..what, 2) end print("  ok  "..what) end

local clock, procs, zipped = 0, {}, {}
local function ReadAll(path) local f = io.open(path, "rb") if f == nil then return nil end local s = f:read("*a") f:close() return s end
local function Sh(cmd) local p = io.popen(cmd) local out = p:read("*a") p:close() return out end

local function Quiet(t) return setmetatable(t or {}, { __index = function() return function() end end }) end
local loadertext = ReadAll(ROOT.."main.lua"):match("(local manifest_paths = {}.-\nend)\ntable.insert%(package.loaders").."\nreturn loadfn"

-- One running program. role: { name=, server=bool, master=bool, user= }
local function Boot(p)
    local g = {}
    p.g, p.tasks, p.mods, p.crashed = g, {}, {}, nil
    p.disk = p.disk or {}
    setmetatable(g, { __index = function(_, k) local v = _G[k] if v == nil then error("variable '"..tostring(k).."' is not declared", 2) end return v end })
    g._G = g
    g.print = function(...) p.log = (p.log or "")..table.concat({ ... }, " ").."\n" end
    g.loadstring = function(s, n) local fn, err = loadstring(s, n) if fn then setfenv(fn, g) end return fn, err end
    g.MODS_ROOT, g.PI = "../mods/", math.pi
    g.kleiloadlua = function(filename)
        local path = filename:gsub("^%.%./mods/", dir.."/mods/"):gsub("^scripts/", ROOT)
        local s = ReadAll(path)
        if s == nil then return nil end
        local fn, err = g.loadstring(s, "@"..filename)
        return fn or err
    end
    g.package = { path = "scripts\\?.lua", loaded = { math = math, string = string, table = table }, loaders = {} }
    g.RequiredFilesForReload = {}
    g.require = function(name)
        if g.package.loaded[name] == nil then
            local fn = p.loadfn(name)
            if type(fn) == "string" then error(fn) end
            local out = fn(name)
            if g.package.loaded[name] == nil then g.package.loaded[name] = out == nil and true or out end
        end
        return g.package.loaded[name]
    end
    g.module = function(name) local m = setmetatable({}, { __index = g }) m._M = m g.package.loaded[name] = m g[name] = m setfenv(2, m) end
    g.TheSim = Quiet({
        SetPersistentString = function(_, n, s) p.disk[n] = s end,
        GetPersistentString = function(_, n, fn) fn(p.disk[n] ~= nil, p.disk[n]) end,
        GetFileModificationTime = function() return 0 end, GetRealTime = function() return clock * 1000 end, FindEntities = function() return {} end,
        QueryServer = function(_, url, fn, method, body)
            assert(url:match("^http://127%.0%.0%.1:"), "the game only allows this computer")
            table.insert(p.tasks, { at = clock, fn = function()
                local f = io.open(dir.."/body", "wb") f:write(body or "") f:close()
                local out = Sh("curl -s -m 8 -w '\n%{http_code}' "..(method == "POST" and "--data-binary @"..dir.."/body " or "").."'"..url.."'")
                local text, code = out:match("^(.*)\n(%d+)$")
                fn(text, code ~= "000", tonumber(code))
            end })
        end,
        ZipAndEncodeString = function(_, s) if not p.zip then error("no such function") end table.insert(zipped, s) return "Z"..#zipped..("."):rep(1500) end,
        DecodeAndUnzipString = function(_, s) return zipped[tonumber(s:match("^Z(%d+)"))] end,
    })
    g.GetTime, g.GetTimeReal = function() return clock end, function() return clock * 1000 end
    p.loadfn = setfenv(assert(loadstring(loadertext)), g)()
    g.LOC = { GetLocaleCode = function() return "en" end }

    -- the mods this program has, as KnownModIndex would list them
    local infos = {}
    for _, name in ipairs(MODS) do local env = {} setfenv(assert(loadfile(dir.."/mods/"..name.."/modinfo.lua")), env)() infos[name] = env end
    g.KnownModIndex = { GetModNames = function() return MODS end, GetModInfo = function(_, n) return infos[n] end, IsModEnabledAny = function() return true end }
    g.IsInFrontEnd = function() return false end
    g.Shutdown = function() p.stopped = true end
    g.ModManager = { InitializeModMain = function(_, modname, env, file)
        local fn = g.kleiloadlua(g.MODS_ROOT..modname.."/"..file)
        if fn == nil then return true end
        if type(fn) == "string" then p.crashed = fn return false end
        local ok, err = pcall(setfenv(fn, env))
        if not ok then p.crashed = err end
        return ok
    end }

    -- the world, the network, the players here
    local function Ent() return { tasks = p.tasks, events = {},
        DoTaskInTime = function(_, t, fn) table.insert(p.tasks, { at = clock + t, fn = fn }) end,
        DoPeriodicTask = function(_, t, fn) table.insert(p.tasks, { at = clock + t, every = t, fn = fn }) end,
        ListenForEvent = function(self, e, fn) self.events[e] = self.events[e] or {} table.insert(self.events[e], fn) end,
        PushEvent = function(self, e, d) table.insert(p.events, e) for _, fn in ipairs(self.events[e] or {}) do fn(self, d) end end } end
    p.events, p.said, p.announced = {}, {}, {}
    g.TheWorld = Ent()
    g.TheWorld.ismastersim, g.TheWorld.ismastershard = p.server == true, p.master == true
    g.TheWorld.HasTag = function() return false end
    g.TheWorld.state = { cycles = p.day or 4, phase = "day", season = "autumn", time = .2, remainingdaysinseason = 10, israining = false, isfullmoon = false }
    g.AllPlayers, g.ThePlayer = {}, false
    g.ThePlayer = nil; rawset(g, "ThePlayer", nil)
    getmetatable(g).__index = function(_, k)
        if k == "ThePlayer" then return nil end
        local v = _G[k] if v == nil then error("variable '"..tostring(k).."' is not declared", 2) end return v
    end
    local function Component(max) local c = { now = max, currenthealth = max }
        function c:GetPercent() return self.now / max end
        function c:SetPercent(v) self.now = v * max end
        function c:DoDelta(d) self.now = self.now + d end
        return c end
    function p.Join(user)
        local e = Ent()
        e.userid, e.prefab, e.tags, e.pocket = user.id, "wilson", { player = true }, {}
        e.GetDisplayName = function() return user.name end
        e.HasTag = function(_, t) return e.tags[t] == true end
        e.GetPosition = function() return setmetatable({ Get = function() return 0, 0, 0 end }, { __add = function(a) return a end }) end
        e.Transform, e.Physics = { GetWorldPosition = function() return 0, 0, 0 end }, Quiet()
        e.components = { health = Component(150), hunger = Component(150), sanity = Component(200), temperature = { GetCurrent = function() return 25 end },
            inventory = { ForEachItem = function(_, fn) for _, i in ipairs(e.pocket) do fn(i) end end, GiveItem = function(_, i) table.insert(e.pocket, i) end } }
        e:ListenForEvent("respawnfromghost", function() e.tags.playerghost = nil p.revived = (p.revived or 0) + 1 end)
        table.insert(g.AllPlayers, e)
        return e
    end
    g.TheShard = { GetShardId = function() return p.master and "1" or "2" end }
    g.SHARDID = { MASTER = "1" }
    g.TheNet = Quiet({ GetIsServer = function() return p.server == true end,
        GetClientTableForUser = function(_, id) for _, u in ipairs(p.users()) do if u.id == id then return { userid = id, name = u.name, admin = u.admin } end end end,
        GetClientTable = function() local t = {} for _, u in ipairs(p.users()) do table.insert(t, { userid = u.id, name = u.name }) end return t end,
        GetServerIsClientHosted = function() return false end, GetSessionIdentifier = function() return "S" end,
        Announce = function(_, t) table.insert(p.announced, t) end,
        SendWorldRollbackRequestToServer = function() p.reset = true end,
    })
    g.STRINGS = { NAMES = dofile("tests/gamedata.lua").STRINGS.NAMES }
    g.PrefabExists = function(n) return n ~= "nonsense" end
    g.SpawnPrefab = function(n) p.spawned = p.spawned or {} table.insert(p.spawned, n)
        return { prefab = n, components = { inventoryitem = {}, combat = Quiet() }, HasTag = function() return false end, Remove = function() end, Transform = Quiet() } end
    g.FindWalkableOffset = function() return nil end
    g.ChatHistory = { SendCommandResponse = function(_, t) table.insert(p.said, t) end }
    g.Networking_Say = function() end
    g.TheFrontEnd = Quiet({ PushScreen = function(_, s) p.popup = s end })
    g.package.loaded["screens/redux/popupdialog"] = function(title, text, buttons) return { title = title, buttons = buttons } end
    g.package.loaded["widgets/livebutton"] = function(note, fn) return { note = note, Click = fn, Kill = function() end } end
    g.DoRestart = function() p.left = true end

    -- the mod environment, and messages between programs
    p.handlers = {}
    local simpost, playerpost = {}, {}
    for _, name in ipairs(MODS) do
        g.package.path = g.MODS_ROOT..name.."\\scripts\\?.lua;"..g.package.path
        local env = { GLOBAL = g, MOD_RPC = {}, CLIENT_MOD_RPC = {}, SHARD_MOD_RPC = {}, env = nil }
        for _, k in ipairs({ "pairs", "ipairs", "print", "math", "table", "type", "string", "tostring", "require" }) do env[k] = g[k] end
        env.GetModConfigData = function(k) if k == "port" then return tonumber(port) end for _, o in ipairs(infos[name].configuration_options or {}) do if o.name == k then return o.default end end end
        local function Register(where) return function(ns, n, fn) env[where][ns] = env[where][ns] or {} env[where][ns][n] = where..n p.handlers[where..n] = fn end end
        env.AddModRPCHandler, env.AddClientModRPCHandler, env.AddShardModRPCHandler = Register("MOD_RPC"), Register("CLIENT_MOD_RPC"), Register("SHARD_MOD_RPC")
        env.SendModRPCToServer = function(id, ...) p.ToServer(id, ...) end
        env.SendModRPCToClient = function(id, user, ...) p.ToClient(id, user, ...) end
        env.SendModRPCToShard = function(id, to, ...) p.ToShard(id, to, ...) end
        env.AddSimPostInit = function(fn) table.insert(simpost, fn) end
        env.AddPlayerPostInit = function(fn) table.insert(playerpost, fn) end
        for _, file in ipairs({ "modworldgenmain.lua", "modmain.lua" }) do g.ModManager:InitializeModMain(name, env, file) end
        if p.stopped then return end
    end
    for _, fn in ipairs(simpost) do fn() end
    p.playerpost = playerpost
end

local HOST, ANN, BOB = { id = "KU_1", name = "Host", admin = true }, { id = "KU_2", name = "Ann" }, { id = "KU_3", name = "Bob" }
local USERS = { HOST, ANN, BOB }
local world, caves = { name = "world", server = true, master = true }, { name = "caves", server = true, zip = true }
local hostgame, anngame, bobgame = { name = "host's game", user = HOST, at = world }, { name = "Ann's game", user = ANN, at = world }, { name = "Bob's game", user = BOB, at = caves }
procs = { world, caves, hostgame, anngame, bobgame }
local games = { hostgame, anngame, bobgame }

for _, p in ipairs(procs) do
    p.users = function() return USERS end
    p.ToServer = function(id, ...) local h = p.at.handlers[id] for _, e in ipairs(p.at.g.AllPlayers) do if e.userid == p.user.id then h(e, ...) end end end
    p.ToClient = function(id, user, ...) for _, c in ipairs(games) do if c.user.id == user and c.online then c.handlers[id](...) end end end
    p.ToShard = function(id, to, ...) for _, s in ipairs({ world, caves }) do if (to == nil or to == "1" and s == world) then s.handlers[id](p.master and "1" or "2", ...) end end end
end

local function Enter(c) -- this player's game loads and joins its world
    c.online = true
    Boot(c)
    c.at.Join(c.user)
    local me = c.Join(c.user)
    me.HUD = { AddChild = function(_, w) c.button = w return w end }
    c.g.ThePlayer = me
    for _, fn in ipairs(c.playerpost) do fn(me) end
    me:PushEvent("playeractivated")
end
local function Everyone(list) for _, s in ipairs(list or { world, caves }) do Boot(s) end for _, c in ipairs(games) do if not c.out then Enter(c) end end end

local STEP = .1
local function Step()
    clock = clock + STEP
    for _, p in ipairs(procs) do
        local due = {}
        for i = #p.tasks, 1, -1 do
            local t = p.tasks[i]
            if t.at <= clock then
                table.insert(due, 1, t.fn)
                if t.every then t.at = clock + t.every else table.remove(p.tasks, i) end
            end
        end
        for _, fn in ipairs(due) do fn(p.g.TheWorld) end
    end
    if world.reset then world.reset = nil Everyone() end -- what the engine does: every program starts over, nobody disconnects
end
local function Run(seconds, cond) -- game time passes no faster than real time, the helper is a real program
    for _ = 1, seconds / STEP do if cond ~= nil and cond() then return true end Step() os.execute("sleep .03") end
    return cond ~= nil and cond() or false
end
local function Toys() local t = {} for _, p in ipairs(procs) do t[#t + 1] = tostring(rawget(p.g, "TOY")) end return table.concat(t, " ") end
local function Chat(c, text) c.at.g.Networking_Say(1, c.user.id, c.user.name, "wilson", text) end
local function Heard(c, pattern) for _, s in ipairs(c.said) do if s:find(pattern, 1, true) then return true end end return false end
local function Player(c) for _, e in ipairs(c.at.g.AllPlayers) do if e.userid == c.user.id then return e end end end
local function Script(name) assert(os.execute(dir.."/"..name..".sh > /dev/null 2>&1") == 0, name) end

Everyone()
Check(Toys() == "one one one one one", "everyone starts with the installed version")
local Server = world.g.require("live/server")
Check(Run(20, function() return Server.HelperAlive() and Server.thinksfor == "Host" end), "the helper is found, and knows whose Claude it is")

print("Talking")
Chat(anngame, "hey claude, how do I beat the deerclops?")
Check(Heard(anngame, "Deerclops. "), "a friend gets an answer from the notes: "..anngame.said[1]:sub(1, 60).."...")
Chat(anngame, "nice weather"); Chat(anngame, "claude")
Check(#anngame.said == 2, "ordinary chat is left alone")
Chat(hostgame, "Claude, can I have some logs?")
Check(Run(20, function() return Heard(hostgame, "Fake answer to: Host says: Claude") or Heard(hostgame, "Fake answer") end), "the host's question goes to Claude and back")
Check(#Player(hostgame).pocket == 3, "and the favour is done, within limits (asked for 3 logs and a deerclops)")
Check(world.spawned ~= nil and not table.concat(world.spawned, " "):find("deerclops"), "no giants on request")

print("Updating")
Script("two")
Check(Run(30, function() return hostgame.button ~= nil end), "a push to the branch shows the host a button: "..tostring(hostgame.button and hostgame.button.note))
Check(anngame.button == nil and Toys() == "one one one one one", "nothing changes until the host says so")
hostgame.button.Click(); hostgame.button = nil
Check(Run(40, function() return Toys() == "two two two two two" end), "one click: surface, caves and all three players run the new version")
Check(not anngame.left and not bobgame.left, "nobody had to leave")
Check(table.concat(world.announced, " ") == "" , "fresh start after the reload")
Run(25)
Check(anngame.disk.claude_live_state:find('"good"') ~= nil, "after 20 seconds it counts as good")

print("Orders from the chat")
Server = world.g.require("live/server")
Player(anngame).tags.playerghost = true; Player(bobgame).tags.playerghost = true
Script("order")
Check(Run(30, function() return world.revived == 1 and caves.revived == 1 end), "both ghosts are revived, one on the surface and one in the caves")
Check(Heard(bobgame, "You owe me"), "and told so")

print("Mistakes")
Script("syntax")
Check(Run(30, function() return Heard(hostgame, "mistake") end), "code that doesn't even load is refused")
Check(Toys() == "two two two two two" and hostgame.button == nil, "and nobody notices")
Script("crash")
Check(Run(30, function() return hostgame.button ~= nil end), "code that loads but crashes gets offered")
hostgame.button.Click(); hostgame.button = nil
Check(Run(40, function() return world.stopped end), "the server stops before the save can be harmed")
world.stopped, caves.stopped = nil, nil
for _, c in ipairs(games) do c.stopped = nil end
Everyone()
Check(Toys() == "two two two two two", "hosting again gives the last good version, for everyone")
Check(world.revived == 1, "old orders are not repeated after a reload")

print("Late and leaving")
bobgame.disk = {}; bobgame.popup = nil
for i, e in ipairs(caves.g.AllPlayers) do if e.userid == BOB.id then table.remove(caves.g.AllPlayers, i) end end
Enter(bobgame)
Check(rawget(bobgame.g, "TOY") == "one" and Run(20, function() return bobgame.popup ~= nil end), "someone joining late gets the update and is asked to rejoin once")
bobgame.popup.buttons[1].cb()
for i, e in ipairs(caves.g.AllPlayers) do if e.userid == BOB.id then table.remove(caves.g.AllPlayers, i) end end
Enter(bobgame)
Check(bobgame.left and rawget(bobgame.g, "TOY") == "two", "and then matches")
Script("one")
Check(Run(30, function() return hostgame.button ~= nil end), "taking the change back is offered too")
Chat(anngame, "claude update")
Check(Heard(anngame, "Only the host"), "friends can't trigger updates")
Chat(hostgame, "claude, update")
Check(Run(40, function() return Toys() == "one one one one one" end), "typing 'claude, update' works like the button")

print("Votes")
Script("stop")
Run(16)
Server = world.g.require("live/server")
Check(not Server.HelperAlive(), "the helper is closed and the game carries on")
Chat(hostgame, "Claude, can I have some logs?")
Check(Heard(hostgame, "Log"), "questions fall back to the notes")
world.g.TheWorld.state.cycles = 19; world.spawned = nil; caves.spawned = nil; caves.g.TheWorld.state.cycles = 19
Check(Run(5, function() return Server.vote ~= nil end), "day 20: he offers to do something")
Chat(anngame, "yes"); Chat(bobgame, "no"); Chat(hostgame, "yeah!")
Check(Run(5, function() return Server.vote == nil end), "the vote ends when everyone has voted, caves included")
local before = #(world.spawned or {}) + #world.events
Check(before > 0 or #(caves.spawned or {}) > 0, "2 to 1: something happens")
Run(5)
Check(Server.vote == nil, "and he doesn't ask again the same day")
print(checks.." checks passed")
