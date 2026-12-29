-- Checks every guide entry against the game's real data. Run: lua5.1 tests/guide_validate.lua
package.path = "scripts/?.lua;tests/?.lua;"..package.path
local G = require("gamedata")
local DB, Facts, Page, Brain = require("guide/db"), require("guide/facts"), require("guide/page"), require("guide/brain")
local db = DB.New(G.STRINGS.NAMES)
local facts = Facts.New({ scrapbook = G.scrapbook, recipes = G.recipes, names = G.STRINGS.NAMES, daylen = G.daylen })
local bad, warn = 0, 0
local function Err(...) bad = bad + 1; print("ERROR", ...) end
local function Warn(...) warn = warn + 1; print("warn ", ...) end
local faqids = {}
for _, f in ipairs(db.faq) do faqids[f.id] = true end

local root = os.getenv("DST_SCRIPTS") or "/home/user/penguin0616/dst_gamescripts"
local prefabs = {}
local p = io.popen("cat "..root.."/prefablist.lua"); for name in p:read("*a"):gmatch('"([%w_]+)"') do prefabs[name] = true end p:close()
for k in pairs(G.scrapbook) do prefabs[k] = true end
local function Exists(name) -- many prefabs are built from string pieces, so also look for the name in the scripts
    if prefabs[name] == nil then
        prefabs[name] = os.execute("grep -rqsF '\""..name.."\"' "..root.."/prefabs "..root.."/map "..root.."/recipes.lua") == 0
    end
    return prefabs[name]
end
for _, k in ipairs({ "werepig", "lookouttower" }) do prefabs[k] = true end -- a tag the scanner turns into an id; our own tower

local function wc(s) local _, n = s:gsub("%S+", ""); return n end
local longest, total, cats = {}, 0, {}
for _, id in ipairs(db.order) do
    local e = db:Get(id)
    total = total + 1; cats[e.cat] = (cats[e.cat] or 0) + 1
    for _, f in ipairs({ "quip", "good", "bad", "tip" }) do
        if type(e[f]) ~= "string" or #e[f] < 4 then Err(id, "missing "..f) end
    end
    for _, x in ipairs(e.see or { id }) do if not Exists(x) then Err(id, "no such prefab "..x) end end
    if not e.title and not e.name and not G.STRINGS.NAMES[id:upper()] then Err(id, "no title") end
    for _, l in ipairs(e.see_also or {}) do if not db:Get(l) and not faqids[l] then Err(id, "bad link "..l) end end
    for _, m in ipairs(e.more or {}) do
        if m.lock and not db:Get(m.lock) then Err(id, "bad lock "..m.lock) end
        if type(m[1]) ~= "string" or type(m[2]) ~= "string" then Err(id, "bad more block") end
    end
    if e.cat == "boss" and not (e.rumour and e.rumour.name and e.rumour.quip and e.rumour.when and e.rumour.prep and e.rumour.hint and e.order) then Err(id, "rumour incomplete") end
    local n = wc(e.quip.." "..e.good.." "..e.bad)
    if n > 62 and not e.book then Warn(id, "card is long: "..n.." words") end
    table.insert(longest, n)
    for _, s in ipairs({ e.quip, e.good, e.bad, e.tip }) do if s and s:find("—") then Err(id, "long dash") end end
    assert(#Page.Build(db, facts, id, {}) > 0); assert(#Page.Build(db, facts, id, {}, true) > 3)
end
table.sort(longest)

-- secrets must not be named in text a player can read before meeting them
local secret = {}
for _, id in ipairs(db.order) do local e = db:Get(id); if e.secret and e.cat ~= "basics" then secret[id] = db:RealTitle(id):lower() end end
secret.krampus, secret.werepig, secret.worm = "krampus", "werepig", "depths worm"
for _, id in ipairs(db.order) do
    local e = db:Get(id)
    if not e.secret and e.cat ~= "handbook" then
        for _, f in ipairs({ "quip", "good", "bad", "tip" }) do
            for sid, name in pairs(secret) do
                if sid ~= id and (" "..e[f]:lower().." "):find("[^%w]"..name:gsub("%p", "%%%0").."[^%w]") then Warn(id, f.." names secret '"..name.."'") end
            end
        end
    end
end
for id, prefab in pairs(db.pictures) do
    if G.scrapbook[prefab] == nil then Err(id, "no picture of "..prefab) end
end
-- how much of what you can see and carry has a hand-written note
local cov, all = {}, {}
for prefab, d in pairs(G.scrapbook) do
    local t = d.type
    all[t] = (all[t] or 0) + 1
    if db.byprefab[prefab] then cov[t] = (cov[t] or 0) + 1 end
end
print(total.." entries"); for k, v in pairs(cats) do io.write(k, "=", v, " ") end print()
for t, n in pairs(all) do io.write(("%s %d/%d  "):format(t, cov[t] or 0, n)) end print()
print("card words: median "..longest[math.floor(#longest / 2)].." max "..longest[#longest])
print(bad.." errors, "..warn.." warnings")
os.exit(bad == 0 and 0 or 1)
