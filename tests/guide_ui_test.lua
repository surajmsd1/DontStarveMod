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

-- how much of the screen the narrator covers right now, in percent
local function Covered() local n = 0 for _, d in ipairs(E.Draw(me.HUD)) do n = n + d.w * d.h end return n / (1280 * 720) * 100 end
local function Face() for _, d in ipairs(E.Draw(me.HUD)) do if d.tex == "avatar_waxwell.tex" then return d end end end

-- Maxwell is in the corner, the welcome comes first, then butterflies
Run(4)
Check("Maxwell is there", Face() ~= nil)
Check("welcome card", Texts(me.HUD):find("Say, pal", 1, true))
E.Put("butterfly", 4, 2)
Run(12)
local function Until(text) for i = 1, 300 do if Texts(me.HUD):find(text, 1, true) then return i end E.Step(.1) end return false end
Check("butterfly remark", Until("So full of protein"))
Check("no paper, no box", (function() for _, d in ipairs(E.Draw(me.HUD)) do if d.kind == "image" and d.tex ~= "avatar_waxwell.tex" then return false end end return true end)())
Check("then the good news, in place of the remark", Until("8 health") and not Texts(me.HUD):find("So full of protein", 1, true))
Check("then the bad news", Until("naughty") and not Texts(me.HUD):find("8 health", 1, true))
Run(12)
Check("then quiet again", not Texts(me.HUD):find("naughty", 1, true) and Face() ~= nil)

-- hidden tentacle says nothing; once out it interrupts
local t = E.Put("tentacle", 5, 0); t.anim = "idle"
Run(3); Check("hidden tentacle not spoiled", not Texts(me.HUD):find("Surprise", 1, true))
t.anim = "atk"; Run(1); Check("sprung tentacle explained", Texts(me.HUD):find("Surprise!", 1, true))

-- inspect: bigger card with a tip and the key hint
ACTIONS.LOOKAT.fn({ doer = me, target = E.Thing("berrybush") })
Check("inspect ends with the tip", Until("Never eat a stack of raw berries"))
me:AddTag("scouting"); Run(1); Check("silent and out of sight while scouting", Face() == nil)
me:RemoveTag("scouting"); Run(1); Check("back after scouting", Face() ~= nil)
-- something nobody wrote about (from another mod, say) still gets a card
require("screens/redux/scrapbookdata").test_mystery = { type = "item", tex = "x.tex", weapondamage = 12, build = "x", bank = "x", anim = "idle" }
STRINGS.NAMES.TEST_MYSTERY = "Test Mystery"
ACTIONS.LOOKAT.fn({ doer = me, invobject = E.Thing("test_mystery") })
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

-- nothing the narrator says covers much of the screen
local tallest, which = 0, nil
local most, brain = 0, book.guide.brain
E.Clear()
for _, id in ipairs(book.guide.db.order) do
    for _, beat in ipairs(Page.Beats(Page.Lines(book.guide.db, { id = id, inspect = true }, brain:Known(), 0), nil, "Click my face or press G for more.")) do
        book.guide.card:Say(beat)
        if book.guide.card.height > tallest then tallest, which = book.guide.card.height, id end
        most = math.max(most, Covered())
    end
end
book.guide.card:Silence()
Check("tallest speech stays small ("..which.." "..tallest..")", tallest < 240)

-- an answer to someone's question: a paragraph, said in pieces, even over a warning
book.guide.brain.current = { id = "dark", pri = 100, start = E.time }
LookoutGuide.Say(me, "Eat the spider gland now. Then back away to the road and light a torch, because it is almost dark. Come back for the logs tomorrow, when you can see what is trying to eat you.")
Check("answers are spoken", Texts(me.HUD):find("Eat the spider gland now", 1, true))
Check("the rest follows", Until("logs tomorrow") and not Texts(me.HUD):find("spider gland", 1, true))
Check("in his handwriting", (function() for _, d in ipairs(E.Draw(me.HUD)) do if d.kind == "text" and d.font == "lookout_kalam" then return true end end end)())
Run(20)

-- the host's button from Claude Live
package.path = package.path..";claude-live/scripts/?.lua"
local clicked = 0
local button = me.HUD:AddChild(require("widgets/livebutton")("Fix the tower menu", function() clicked = clicked + 1 end))
Check("the update button names the change", Texts(me.HUD):find("Load the new version", 1, true) and Texts(me.HUD):find("Fix the tower menu", 1, true))
button:Kill()

-- saving and coming back
Run(6)
local saved = E.files["lookout_guide_TESTSESSION"]
Check("progress saved", saved ~= nil and saved:find("butterfly", 1, true))
me:Remove(); E.Step(.1)
Check("clean exit", true)
print(("%d checks passed, %d pages drawn, tallest speech %s %d px, at most %.0f%% of the screen"):format(passed, count, which, tallest, most))
