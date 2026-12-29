-- A pretend 35-day game for Wilson and a friend, fed through the guide's real code.
-- lua5.1 tests/playthrough.lua [all|calm|rare] [out.json]
local E = dofile("tests/engine.lua")
local pace = arg[1] or "all"
math.randomseed(7)
local world = E.NewWorld()
local env = E.ModEnv({ guide_key = 103, guide_pace = pace }); E.Strict()
local Brain, Page = require "guide/brain", require "guide/page"

-- What each stop on the way shows: tile, things that are always there, things that wander past
local P = {
    portal = { "GRASS", "multiplayer_portal grass sapling flower", "butterfly" },
    meadow = { "GRASS", "grass sapling flower carrot_planted berrybush evergreen", "butterfly rabbit rabbithole bee crow" },
    forest = { "FOREST", "evergreen evergreen_sparse red_mushroom green_mushroom flint pinecone", "spiderden spider robin pighouse" },
    rocky = { "ROCKY", "rock1 rock2 flint rocks", "tallbirdnest tallbird" },
    savanna = { "SAVANNA", "grass rabbithole", "beefalo rabbit poop" },
    birch = { "DECIDUOUS", "deciduoustree catcoonden berrybush sapling red_mushroom", "catcoon pigking pighouse pigman beehive killerbee" },
    swamp = { "MARSH", "reeds marsh_tree marsh_bush spidernet pond_mos", "merm mermhouse mosquito tentacle" },
    desert = { "DESERT_DIRT", "cactus oasis_cactus houndmound houndbone buzzard", "tumbleweed lightninggoat" },
    chess = { "CHECKER", "knight bishop rook marblepillar statueharp" , "" },
    road = { "FOREST", "evergreen gravestone mound statuemaxwell wormhole", "crow" },
    coast = { "GRASS", "driftwood_log bullkelp_beachedroot saltstack", "puffin" },
    caves = { "CAVE", "stalagmite flower_cave bat cavelight slurtlehole", "monkeybarrel monkey rabbithouse bunnyman" },
    base = { "GRASS", "firepit researchlab treasurechest", "" },
    graveyard = { "FOREST", "gravestone mound", "ghost" },
    lookout = { "FOREST", "lookouttower evergreen", "" },
}
-- Day by day. at = seconds into the day; go = a stop; get = what goes into the pockets
local S = {
 { { 0, go = "portal" }, { 25, get = "cutgrass twigs flint" }, { 60, go = "meadow", get = "axe" }, { 110, get = "berries carrot" }, { 170, go = "forest", get = "log pinecone" }, { 215, do_ = function(p) p.equip.hands = E.Thing("pickaxe") end },
   { 240, go = "rocky", get = "rocks goldnugget nitre" }, { 300, go = "meadow", get = "petals butterflywings" }, { 330, see = "rabbit", get = "trap morsel" }, { 400, get = "torch" }, { 425, see = "campfire", get = "cookedmorsel" } },
 { { 0, go = "meadow" }, { 40, go = "road" }, { 100, go = "rocky", get = "marble" }, { 180, go = "savanna", get = "manure poop" }, { 260, get = "backpack", hunger = .28 }, { 300, get = "berries_cooked", hunger = .6 }, { 380, see = "campfire" } },
 { { 0, go = "birch" }, { 90, go = "birch", hits = 1, health = .75, get = "stinger honey" }, { 200, go = "forest", hits = 2, health = .55, get = "silk spidergland monstermeat" }, { 270, get = "healingsalve", health = .7 }, { 330, see = "campfire" } },
 { { 0, go = "road" }, { 60, go = "swamp", get = "cutreeds" }, { 120, spring = "tentacle", health = .22 }, { 150, go = "meadow", get = "tentaclespots" }, { 260, health = .6, get = "footballhat pigskin" }, { 330, see = "campfire" } },
 { { 0, go = "base", get = "cutstone boards" }, { 60, see = "cookpot", get = "charcoal" }, { 130, go = "meadow", get = "meatballs" }, { 220, see = "icebox meatrack", get = "gears" }, { 330, go = "base", sanity = .55 } },
 { { 0, go = "base" }, { 100, go = "lookout" }, { 200, go = "coast" }, { 330, go = "base", sanity = .7 } },
 { { 0, go = "savanna", get = "beefalowool" }, { 100, go = "base", see = "slow_farmplot farm_plow", get = "seeds" }, { 330, hounds = true }, { 360, see = "hound", hits = 2, get = "houndstooth" }, { 420, go = "base" } },
 { { 0, go = "base", see = "researchlab2", get = "armorwood spear" }, { 100, go = "desert", get = "cactus_meat" }, { 330, go = "base" } },
 { { 0, go = "chess", get = "trinket_6" }, { 160, go = "base", see = "tent" }, { 330, go = "base" } },
 { { 0, go = "birch", get = "hambat" }, { 100, go = "graveyard", get = "amulet" }, { 330, go = "base", full = true } },
 { { 0, go = "road", share = "caves" }, { 120, go = "base", see = "lightning_rod" }, { 330, go = "base" } },
 { { 0, cave = true, go = "caves", get = "lightbulb lantern" }, { 200, get = "slurtleslime rope" }, { 330, cave = false, go = "base" } },
 { { 0, go = "base", see = "birdcage", get = "birdtrap" }, { 330, go = "base" } },
 { { 0, go = "meadow", get = "bugnet butterfly" }, { 200, go = "base", see = "beebox" }, { 330, go = "base" } },
 { { 0, go = "forest", rain = true, wet = 35 }, { 150, get = "umbrella", wet = 10 }, { 330, go = "base", rain = false, wet = 0 } },
 { { 0, go = "base", get = "heatrock" }, { 330, go = "base" } },
 { { 0, go = "savanna" }, { 200, go = "base" }, { 340, hounds = true }, { 370, see = "hound firehound" } },
 { { 0, go = "base", get = "winterhat" }, { 330, go = "base" } },
 { { 0, go = "rocky" }, { 330, go = "base" } },
 { { 0, go = "base", see = "dragonflyfurnace" }, { 330, go = "base", full = false } },
 { { 0, go = "base" }, { 60, go = "meadow", temp = 3 }, { 120, go = "base", temp = 25 }, { 200, go = "rocky", get = "ice" } },
 { { 0, go = "coast", see = "penguin" }, { 200, go = "base" } },
 { { 0, go = "forest", see = "walrus_camp walrus" }, { 200, go = "base", get = "blowdart_pipe" } },
 { { 0, go = "base" }, { 200, go = "savanna" } }, { { 0, go = "base" } }, { { 0, go = "rocky" } }, { { 0, go = "base" } }, { { 0, go = "forest" }, { 200, go = "base" } }, { { 0, go = "base" } },
 { { 0, go = "base" }, { 330, go = "savanna" }, { 350, see = "deerclops" }, { 460, get = "deerclops_eyeball" } },
 { { 0, go = "base" } }, { { 0, go = "forest", spring = "leif" } }, { { 0, go = "base" } }, { { 0, go = "swamp" } }, { { 0, go = "base" } },
}

env.Load("guide_main.lua")
local me = E.NewPlayer("Suraj", "wilson"); rawset(_G, "ThePlayer", me)
E.NewPlayer("Rowan", "willow")
local log = {}
local day, second = 1, 0
local stop, lastid = "portal", nil
local pagecard = Page.Card
Page.Card = function(db, id, ...) lastid = id; return pagecard(db, id, ...) end
local GuideCard = require "widgets/guidecard"
local present = GuideCard.Present
GuideCard.Present = function(self, content, ...)
    table.insert(log, { day = day, at = second, stop = stop, phase = world.state.phase, id = content.musing == nil and lastid or nil, title = content.title, musing = content.musing, quip = content.quip, good = content.good, bad = content.bad, tip = content.tip, lead = content.lead, inspect = content.inspect or nil })
    return present(self, content, ...)
end
for _, fn in ipairs(env.playerpostinits) do fn(me) end
me:PushEvent("playeractivated")

local pockets = 0
local function Near() local a, r = math.random() * 6.28, 4 + math.random() * 10 return math.cos(a) * r, math.sin(a) * r end
local function See(list) for name in list:gmatch("%S+") do E.Put(name, Near()) end end
local wander = {}
local function Do(p, a)
    if a.go then
        stop = a.go
        E.Clear(); local place = P[a.go]; E.tile = place[1]; E.road = a.go == "road"; See(place[2]); wander = {}
        for name in place[3]:gmatch("%S+") do table.insert(wander, name) end
        for _, t in ipairs(E.things) do if t.prefab == "tentacle" then t.anim = "idle" end end
    end
    if a.see then See(a.see) end
    if a.spring then E.Put(a.spring, 3, 1); p:PushEvent("attacked") end
    if a.get then for name in a.get:gmatch("%S+") do pockets = pockets % 11 + 1; p.items[pockets] = E.Thing(name) end end
    if a.full ~= nil then for i = 12, 15 do p.items[i] = a.full and E.Thing("log") or nil end end
    for i = 1, a.hits or 0 do p:PushEvent("attacked") end
    for k in pairs(p.stats) do if a[k] ~= nil then p.stats[k] = a[k] end end
    if a.wet then p.stats.wet = a.wet end
    if a.hounds then p:PushEvent("houndwarning", 1) end
    if a.cave ~= nil then if a.cave then world:AddTag("cave") else world:RemoveTag("cave") end end
    if a.rain ~= nil then world.state.israining = a.rain end
    if a.share then env.handlers[env.CLIENT_MOD_RPC.LookoutGuide.Tell]("found", a.share, "Rowan") end
    if a.do_ then a.do_(p) end
end
local st = world.state
for d = 1, #S do
    day = d; st.cycles = d - 1
    st.season = d <= 20 and "autumn" or "winter"; st.remainingdaysinseason = d <= 20 and 21 - d or 36 - d
    local i = 1
    for half = 0, 959 do
        second = half / 2; st.time = second / 480
        st.phase = second < 300 and "day" or second < 420 and "dusk" or "night"
        st.isfullmoon = d % 20 == 11
        while S[d][i] and S[d][i][1] <= second do Do(me, S[d][i]); i = i + 1 end
        if half % 50 == 49 and #wander > 0 then -- something new wanders past every 25 seconds
            local t = E.Put(table.remove(wander, 1), Near()); if t.prefab == "tentacle" then t.anim = "idle" end
        end
        E.Step(.5)
    end
end

local perday, musings = {}, 0
for _, c in ipairs(log) do if c.musing then musings = musings + 1 else perday[c.day] = (perday[c.day] or 0) + 1 end end
local line, total = {}, 0
for d = 1, #S do line[d] = perday[d] or 0; total = total + line[d] end
print(pace..": "..total.." tips and "..musings.." remarks in "..#S.." days. Tips per day: "..table.concat(line, " "))
if arg[2] then local f = io.open(arg[2], "w"); f:write(dofile("tests/json.lua")(log)); f:close() end
