-- Runs the guide's real game code against the stand-in engine. Run: lua5.1 tests/guide_ui_test.lua
local E = dofile("tests/engine.lua")
local passed = 0
local function Check(what, ok) if not ok then error("FAILED: "..what, 2) end passed = passed + 1 end
local world = E.NewWorld()
local env = E.ModEnv({ guide_key = 103 })
E.Strict()
env.Load("guide_main.lua")

local me = E.NewPlayer("Suraj")
rawset(_G, "ThePlayer", me)
for _, fn in ipairs(env.playerpostinits) do fn(me) end
me:PushEvent("playeractivated")
local function Run(seconds) for _ = 1, seconds * 10 do E.Step(.1) end end
local function Texts(widget) local t = {} for _, d in ipairs(E.Draw(widget)) do if d.kind == "text" then table.insert(t, d.str) end end return (table.concat(t, " / "):gsub("%s+", " ")) end

-- the welcome card, then butterflies
Run(6)
Check("welcome card", Texts(me.HUD):find("Say, pal", 1, true))
E.Put("butterfly", 4, 2)
Run(19)
Check("butterfly card", Texts(me.HUD):find("So full of protein", 1, true))
Check("good and bad shown", Texts(me.HUD):find("8 health", 1, true) and Texts(me.HUD):find("naughty", 1, true))

-- hidden tentacle says nothing; once out it interrupts
local t = E.Put("tentacle", 5, 0); t.anim = "idle"
Run(3); Check("hidden tentacle not spoiled", not Texts(me.HUD):find("Surprise", 1, true))
t.anim = "atk"; Run(1); Check("sprung tentacle explained", Texts(me.HUD):find("Surprise!", 1, true))

-- inspect: bigger card with a tip and the key hint
ACTIONS.LOOKAT.fn({ doer = me, target = E.Thing("berrybush") })
Run(1); Check("inspect card has the tip", Texts(me.HUD):find("Never eat a stack of raw berries", 1, true))
-- something nobody wrote about still gets a card
ACTIONS.LOOKAT.fn({ doer = me, invobject = E.Thing("pumpkincookie") })
Run(1); Check("auto card", Texts(me.HUD):find("label says", 1, true))
ACTIONS.LOOKAT.fn({ doer = me, target = E.Thing("berrybush") }); Run(1)

-- the key opens the page of the card on screen
TheInput.keys[103]()
local book = TheFrontEnd:GetActiveScreen()
Check("book opens on that page", book ~= nil and Texts(book):find("The Gobbler", 1, true))
local Page = require "guide/page"

-- draw every single page, both before and after everything is known
local count = 0
local function All() for _, id in ipairs(book.guide.db.order) do book:Open({ id = id }); E.Step(.03); count = count + 1; local list = E.Draw(book); assert(#list > 10)
    for _, d in ipairs(list) do if d.kind == "text" and d.clip and d.clip[3] > 500 then assert(d.x + d.w / 2 <= d.clip[1] + d.clip[3] + 6, id..": text runs off the page: "..d.str:sub(1, 40)) end end end end
All()
for _, id in ipairs(book.guide.db.order) do book.known[id] = true end
All()
for _, sec in ipairs(book.guide.db.faq) do book:Open({ faq = sec.id }) end
for _, cat in ipairs(book.guide.db.CATEGORIES) do book:ShowCategory(cat) end
Check("every page draws", count == 2 * #book.guide.db.order)
book.pendingsearch = "winter hat"; E.Step(.03)
Check("search finds", Texts(book):find("Winter Hat", 1, true))
book.pendingsearch = "zzzz"; E.Step(.03); Check("search finds nothing politely", Texts(book):find("How mysterious", 1, true))

-- Pearl's list through the server
world.components.messagebottlemanager = { GetHermitCrab = function() return { components = { friendlevels = { level = 3, friendlytasks = { [1] = { complete = true }, [4] = { complete = true }, [5] = {} } } } } end }
book:Open({ id = "pearl" }); Run(1)
Check("pearl's level", Texts(book):find("Friendship 3 of 10", 1, true))
TheFrontEnd.keyclose = book:OnRawKey(103, false)
Check("key closes the book", TheFrontEnd:GetActiveScreen() == nil)

-- cards of every entry fit on screen
local tallest, which = 0, nil
E.Clear()
for _, id in ipairs(book.guide.db.order) do
    if not book.guide.db:Get(id).book then
        ACTIONS.LOOKAT.fn({ doer = me, target = E.Thing(book.guide.db:Get(id).see[1] or "axe") })
        for k in pairs(me.HUD.children) do if k.height and k.height > tallest then tallest, which = k.height, id end end
    end
end
Check("tallest inspect card fits ("..which.." "..tallest..")", tallest < 480)

-- saving and coming back
Run(6)
local saved = E.files["lookout_guide_TESTSESSION"]
Check("progress saved", saved ~= nil and saved:find("butterfly", 1, true))
me:Remove(); E.Step(.1)
Check("clean exit", true)
print(passed.." checks passed, "..count.." pages drawn, tallest card "..which.." "..math.floor(tallest).." px")
