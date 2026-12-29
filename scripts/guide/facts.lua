-- Exact numbers, read from the game's own data at runtime so they never go stale.
local Facts = {}
Facts.__index = Facts

-- src: { scrapbook=, recipes=, names=, cooktags=function(prefab)->{tag=n}, daylen=480 }
function Facts.New(src) return setmetatable({ src = src }, Facts) end

local function Round(n)
    if type(n) ~= "number" then return tostring(n) end
    if math.abs(n - math.floor(n + .5)) < .05 then return tostring(math.floor(n + .5)) end
    return string.format("%.1f", n)
end
local function Signed(n) return (n > 0 and "+" or "")..Round(n) end
Facts.Signed = Signed

function Facts:Name(prefab) return self.src.names[string.upper(prefab)] or prefab end

function Facts:Data(prefab) return self.src.scrapbook[prefab] end

-- { {label, value}, ... }
function Facts:Rows(prefab)
    local d, rows = self:Data(prefab), {}
    local function Add(label, value) table.insert(rows, { label, value }) end
    if d ~= nil then
        if d.health ~= nil then Add("Health", Round(d.health)) end
        if d.damage ~= nil and d.damage ~= 0 then Add("Hits for", Round(d.damage)) end
        if d.weapondamage ~= nil then Add("Weapon damage", Round(d.weapondamage)) end
        if d.absorb_percent ~= nil then Add("Blocks", Round(d.absorb_percent * 100).."%") end
        if d.armor ~= nil then Add("Armour", Round(d.armor)) end
        if d.finiteuses ~= nil then Add("Uses", Round(d.finiteuses)) end
        if d.hungervalue ~= nil or d.healthvalue ~= nil then
            Add("Eaten", string.format("%s health, %s hunger, %s sanity", Signed(d.healthvalue or 0), Signed(d.hungervalue or 0), Signed(d.sanityvalue or 0)))
        end
        if type(d.perishable) == "number" then Add("Spoils in", Round(d.perishable / self.src.daylen).." days") end
    end
    local tags = self.src.cooktags ~= nil and self.src.cooktags(prefab) or nil
    if tags ~= nil then
        local parts = {}
        for _, tag in ipairs({ "meat", "monster", "fish", "egg", "veggie", "fruit", "sweetener", "dairy", "frozen", "inedible", "decoration", "fat", "seed", "magic" }) do
            if tags[tag] ~= nil then table.insert(parts, tag.." "..Round(tags[tag])) end
        end
        if #parts > 0 then Add("In the pot", table.concat(parts, ", ")) end
    end
    local r = self.src.recipes[prefab]
    if r ~= nil then
        local parts = {}
        for _, ing in ipairs(r.ingredients or {}) do table.insert(parts, Round(ing.amount).." "..self:Name(ing.type)) end
        if #parts > 0 then Add("Made from", table.concat(parts, ", ")) end
    end
    return rows
end

-- Things this is an ingredient of, everyday ones first, no character-only recipes.
function Facts:UsedIn(prefab, limit)
    if self.usedin == nil then
        self.usedin = {}
        for name, r in pairs(self.src.recipes) do
            if r.builder_tag == nil and r.builder_skill == nil and self.src.names[string.upper(name)] ~= nil then
                local lvl = 0
                for _, v in pairs(r.level or {}) do if type(v) == "number" then lvl = lvl + v end end
                for _, ing in ipairs(r.ingredients or {}) do
                    self.usedin[ing.type] = self.usedin[ing.type] or {}
                    table.insert(self.usedin[ing.type], { name = self:Name(name), lvl = lvl, id = name })
                end
            end
        end
        for _, list in pairs(self.usedin) do
            table.sort(list, function(a, b) if a.lvl ~= b.lvl then return a.lvl < b.lvl end return a.name < b.name end)
        end
    end
    local out, seen = {}, {}
    for _, x in ipairs(self.usedin[prefab] or {}) do
        if not seen[x.name] and #out < (limit or 14) then seen[x.name] = true; table.insert(out, x.name) end
    end
    return out
end

local GOODHEAD = { food = "food", weapon = "a weapon", armor = "armour" }

-- A plain card for things nobody wrote about, so nothing in the world is blank.
function Facts:AutoEntry(prefab)
    local d, name = self:Data(prefab), self.src.names[string.upper(prefab)]
    if d == nil or name == nil then return nil end
    local good, bad = {}, {}
    if d.type == "food" then
        for _, v in ipairs({ { d.healthvalue, "health" }, { d.hungervalue, "hunger" }, { d.sanityvalue, "sanity" } }) do
            if v[1] ~= nil and v[1] ~= 0 then table.insert(v[1] > 0 and good or bad, Signed(v[1]).." "..v[2]) end
        end
    end
    if d.weapondamage ~= nil then table.insert(good, "hits for "..Round(d.weapondamage)) end
    if d.absorb_percent ~= nil then table.insert(good, "blocks "..Round(d.absorb_percent * 100).."% of damage") end
    if d.damage ~= nil and d.damage ~= 0 then table.insert(bad, "hits for "..Round(d.damage)) end
    if d.health ~= nil and d.type ~= "thing" then table.insert(bad, "has "..Round(d.health).." health") end
    local used = self:UsedIn(prefab, 3)
    if #used > 0 then table.insert(good, "goes into "..table.concat(used, ", ")) end
    if type(d.perishable) == "number" then table.insert(bad, "spoils in "..Round(d.perishable / self.src.daylen).." days") end
    if d.finiteuses ~= nil then table.insert(bad, "wears out after "..Round(d.finiteuses).." uses") end
    if #good == 0 and #bad == 0 then return nil end
    local function Sentence(list, empty)
        if #list == 0 then return empty end
        local str = table.concat(list, ", ")
        return string.upper(string.sub(str, 1, 1))..string.sub(str, 2).."."
    end
    return { id = prefab, title = name, cat = "auto", see = { prefab }, pri = 30, quip = "I never got round to writing about this one. Here's what the label says.",
        good = Sentence(good, "If there's a use for it, I haven't found one."), bad = Sentence(bad, "Nothing I know of. That's what worries me.") }
end

return Facts
