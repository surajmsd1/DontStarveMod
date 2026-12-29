-- Runs Suraj's Challenge against the stand-in engine: every event, every box, the narrator.
-- lua5.1 tests/challenge_test.lua
local E = dofile("tests/engine.lua")
package.path = "surajs-challenge/scripts/?.lua;"..package.path
local passed = 0
local function Check(what, ok) if not ok then error("FAILED: "..what, 2) end passed = passed + 1 end
local realprint = print
function print(...) local s = tostring((...)); if s:find("ERROR") then error("logged: "..s) end end

local world = E.NewWorld()
world.watch = {}
function world:WatchWorldState(k, fn) self.watch[k] = fn end
TheNet.Announce = function(_, m) assert(type(m) == "string"); E.said = m end

-- anything may be spawned, but only if the game (or this mod) has such a prefab; the game builds its _cooked names in code
local known = {}
local p = io.popen("grep -rhoE '\"[a-z0-9_]+\"' "..E.root.."prefabs "..E.root.."prefabskins.lua | sort -u")
for l in p:lines() do known[l:sub(2, -2)] = true end p:close()
local spawned, bad = {}, {}
local function Component() return E.Quiet({ maxhealth = 100, currenthealth = 100, numslots = 9 }) end
function SpawnPrefab(name)
    if not known[name] and not name:find("box$") and not (name:find("_cooked$") and known[name:gsub("_cooked$", "")]) then bad[name] = true end
    spawned[name] = (spawned[name] or 0) + 1
    local t = E.Thing(name)
    t.Transform.SetPosition = function(_, x, y, z) assert(type(x) == "number" and type(z) == "number"); t.x, t.z = x, z end
    t.Physics, t.AnimState, t.SoundEmitter = E.Quiet(), E.Quiet({ IsCurrentAnimation = function() return false end }), E.Quiet()
    t.components = setmetatable({}, { __index = function(c, k) c[k] = Component() return c[k] end })
    return t
end
FRAMES = 1 / 30

local env = E.ModEnv({}); env.Load = nil
local prefabpost
env.AddPrefabPostInit = function(_, fn) prefabpost = fn end
env.Asset = function() return {} end
STRINGS.CHARACTERS = STRINGS.CHARACTERS or { GENERIC = { DESCRIBE = {} } }
rawset(_G, "ThePlayer", nil)
E.Strict()
local f = assert(loadfile("surajs-challenge/modmain.lua")); setfenv(f, env); f()
local me = E.NewPlayer("Suraj"); rawset(_G, "ThePlayer", me)
me.HUD.root = me.HUD
me.components = setmetatable({}, { __index = function(c, k) c[k] = Component() return c[k] end })
env.SendModRPCToClient = function(id, user, ...) assert(id); env.handlers[id](...) end
for _, fn in ipairs(env.playerpostinits) do fn(me) end
prefabpost(world)
local function Run(s) for _ = 1, s * 2 do E.Step(.5) end end
Run(8)
local d = rawget(_G, "SurajsChallenge")
Check("director is up", d ~= nil and d:GetEventCount() > 20)
Check("greeting shown", me._surajs_master ~= nil and me._surajs_master._busy)

for id in pairs(d.events) do
    Check("event "..id, d:TriggerEvent(id, me)); Run(400)
end
local names = {} for n in pairs(bad) do table.insert(names, n) end
Check("unknown prefabs: "..table.concat(names, ", "), #names == 0)
for _, box in ipairs({ "cursed", "golden", "normal" }) do Check(box, d:TriggerBoxEvent(box, me)); Run(400) end

-- one event per dawn, none twice
local count, real = 0, d.TriggerRandomEvent
d.TriggerRandomEvent = function(self, k, ...) if k == "daily" then count = count + 1 end return real(self, k, ...) end
for day = 1, 10 do world.state.cycles = day; world.watch.phase(world, "day"); world.watch.phase(world, "dusk"); world.watch.phase(world, "day"); Run(480) end
Check("ten dawns, about ten events (boss fights skip a day), got "..count, count >= 7 and count <= 10)
world.watch.season(world, "winter"); Run(400)
me:PushEvent("death"); Run(20)
local n = 0 for _ in pairs(spawned) do n = n + 1 end
realprint(passed.." checks passed, "..d:GetEventCount().." events run, "..n.." different things spawned")
