-- The price of travelling between towers, on the server and in the menu. Run from the mod folder: lua5.1 tests/tower_test.lua
local E = dofile("tests/engine.lua")
local T = require "towertravel"
local function Traveller(max, current)
    local s = { max = max, current = current }
    function s:DoDelta(d) self.current = self.current + d end
    return { components = { sanity = s } }, s
end
for who, c in pairs({ Wilson = { 200, 25 }, Wickerbottom = { 250, 31 }, Wurt = { 150, 19 }, Willow = { 120, 15 }, Webber = { 100, 13 }, Wes = { 75, 9 } }) do
    local p, s = Traveller(c[1], c[1])
    assert(T.Pay(p) and s.current == c[1] - c[2], who.." should pay "..c[2])
    p, s = Traveller(c[1], c[2])
    assert(T.Pay(p) and s.current == 0, who.." can spend the last of it")
    p, s = Traveller(c[1], c[2] - 1)
    assert(not T.Pay(p) and s.current == c[2] - 1, who.." can't afford it and loses nothing")
end
assert(T.Pay({ components = {} }), "no sanity, no price")

for _, name in ipairs({ "BUTTONFONT", "BODYTEXTFONT", "TITLEFONT" }) do if rawget(_G, name) == nil then _G[name] = "x" end end
MysteryBox_SharedTowers = { ["9_9"] = { x = 9, z = 9, name = "Pearl's Marsh" } }
E.NewWorld()
local me = E.NewPlayer("Tester", "wes")
me.replica.sanity.Max = function() return 75 end
local screen = require("screens/towernetworkscreen")(me, E.Put("lookouttower", 0, 0))
assert(screen.cost:GetString() == "Travel cost: 9 Sanity", screen.cost:GetString())
print("tower travel: all prices right, on the server and in the menu")
