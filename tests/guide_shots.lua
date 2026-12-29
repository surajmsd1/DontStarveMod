-- Writes what the card and book would draw to a JSON file, for render.js. lua5.1 tests/guide_shots.lua out.json
local E = dofile("tests/engine.lua")
local enc = dofile("tests/json.lua")
E.NewWorld()
local env = E.ModEnv({ guide_key = 103 }); E.Strict(); env.Load("guide_main.lua")
local me = E.NewPlayer("Suraj"); rawset(_G, "ThePlayer", me)
for _, fn in ipairs(env.playerpostinits) do fn(me) end
me:PushEvent("playeractivated")
local function Run(s) for _ = 1, s * 20 do E.Step(.05) end end
local shots = {}
local function Shot(name, w) shots[name] = E.Draw(w) end
Run(3); E.Put("butterfly", 1, 1); Run(18); Shot("card_butterfly", me.HUD)
ACTIONS.LOOKAT.fn({ doer = me, target = E.Thing("butterfly") }); Run(1); Shot("inspect_butterfly", me.HUD)
env.handlers[env.CLIENT_MOD_RPC.LookoutGuide.Tell]("found", "swamp", "Rowan"); Run(26); Shot("shared_swamp", me.HUD)
E.Clear(); Run(130); for _ = 1, 600 do if Run(1) or E.Draw(me.HUD)[1] and #E.Draw(me.HUD) < 6 and #E.Draw(me.HUD) > 2 then break end end; Shot("musing", me.HUD)
TheInput.keys[103]()
local book = TheFrontEnd:GetActiveScreen()
local function Page(name, where) book:Open(where); Run(.1); Shot(name, book) end
Page("page_butterfly", { id = "butterfly" }); Page("page_boss_veiled", { id = "deerclops" })
book:ShowCategory({ id = "boss", name = "Giants" }); book.known.deerclops = true; Page("page_boss", { id = "deerclops" })
book:ShowContents(); Page("faq", { faq = "faq_heal" }); book:ShowResults("crock pot"); Page("page_swamp", { id = "swamp" })
Page("page_crockpot", { id = "crockpot" }); book.guide.pearl = "3|1,4,6"; Page("pearl", { id = "pearl" })
local f = io.open(arg[1], "w"); f:write(enc(shots)); f:close()
