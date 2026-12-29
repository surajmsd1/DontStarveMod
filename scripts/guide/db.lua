-- Loads every entry file and answers lookups. No game calls: also runs in the tests.
local DB = {}
DB.__index = DB

local FILES = { "survival", "nature", "creatures", "food", "gear", "places", "bosses", "characters", "handbook", "more", "kitchen", "wardrobe", "workshop", "wilds", "festivals" }

DB.CATEGORIES = { -- order shown in the book
    { id = "basics",    name = "Staying alive" },
    { id = "creature",  name = "Creatures" },
    { id = "boss",      name = "Giants" },
    { id = "nature",    name = "Things that grow" },
    { id = "food",      name = "Food" },
    { id = "gear",      name = "Things you make" },
    { id = "place",     name = "Places" },
    { id = "handbook",  name = "Handbook" },
    { id = "character", name = "Characters" },
}

local DEFAULT_PRI = { boss = 98, character = 97, basics = 80, place = 75, creature = 72, food = 50, gear = 48, nature = 45, handbook = 0 }

-- names: table of PREFAB -> display name (STRINGS.NAMES in the game)
function DB.New(names)
    local self = setmetatable({ entries = {}, order = {}, byprefab = {}, bytile = {}, conditions = {}, names = names or {} }, DB)
    local function E(id)
        return function(t)
            assert(self.entries[id] == nil, "guide: duplicate entry "..id)
            t.id = id
            t.cat = t.cat or "nature"
            t.pri = t.pri or DEFAULT_PRI[t.cat]
            t.see = t.see or (t.when == nil and { id } or {}) -- by default an entry is about its own prefab
            self.entries[id] = t
            table.insert(self.order, id)
            for _, prefab in ipairs(t.see) do
                assert(self.byprefab[prefab] == nil, "guide: "..prefab.." belongs to both "..id.." and "..tostring(self.byprefab[prefab]))
                self.byprefab[prefab] = id
            end
            for _, tile in ipairs(t.tile or {}) do self.bytile[tile] = id end
            if t.when ~= nil then table.insert(self.conditions, id) end
        end
    end
    -- shorthand for entries that are only the four lines
    local function T(id, name, cat, quip, good, bad, tip, extra)
        local t = extra or {}
        t.name, t.cat = t.name or name, t.cat or cat
        t.quip, t.good, t.bad, t.tip = quip, good, bad, tip
        E(id)(t)
    end
    for _, file in ipairs(FILES) do require("guide/entries/"..file)(E, T) end
    for id, prefabs in pairs(require("guide/entries/variants")) do -- cooked, taller, golden: same page as the original
        for _, prefab in ipairs(prefabs) do
            assert(self.byprefab[prefab] == nil, "guide: "..prefab.." belongs to both "..id.." and "..tostring(self.byprefab[prefab]))
            self.byprefab[prefab] = id
            table.insert(self.entries[id].see, prefab)
        end
    end
    self.faq = require("guide/entries/faq")
    self.musings = require("guide/entries/musings")
    self.lines = require("guide/entries/lines")
    self.pictures = require("guide/entries/pictures")
    return self
end

function DB:Get(id) return self.entries[id] end

-- Makes a plain entry from the game's own numbers for a prefab nobody wrote about.
-- Returns the id to use, or nil when there is nothing to say.
function DB:IdFor(prefab, facts)
    local id = self.byprefab[prefab]
    if id == nil and facts ~= nil then
        local e = self.entries[prefab] == nil and facts:AutoEntry(prefab) or nil
        self.byprefab[prefab] = e ~= nil and prefab or false
        if e ~= nil then self.entries[prefab] = e end
        id = self.byprefab[prefab]
    end
    return id or nil
end

-- What to put in the photograph of a page, chapter or FAQ section: { avatar= } or { prefabs= }, or nil.
function DB:Picture(id)
    local p, e = self.pictures[id], self.entries[id]
    if p ~= nil then return { prefabs = { p } } end
    if e == nil then return nil end
    local who = string.match(id, "^char_(.+)")
    if who ~= nil then return { avatar = who } end
    return #e.see > 0 and { prefabs = e.see } or nil
end

function DB:RealTitle(id)
    local e = self.entries[id]
    if e == nil then return self.names[string.upper(id)] or id end
    return e.title or e.name or self.names[string.upper(id)] or id
end

-- A secret stays "???" (or a rumour, for giants) until `known[id]` is set.
function DB:Title(id, known)
    local e = self.entries[id]
    if e ~= nil and e.secret and not known[id] then
        return e.rumour ~= nil and e.rumour.name or "???"
    end
    return self:RealTitle(id)
end

function DB:IsVeiled(id, known)
    local e = self.entries[id]
    return e ~= nil and e.secret == true and not known[id]
end

function DB:InCategory(cat)
    local list = {}
    for _, id in ipairs(self.order) do
        if self.entries[id].cat == cat then table.insert(list, id) end
    end
    if cat == "boss" then
        table.sort(list, function(a, b) return self.entries[a].order < self.entries[b].order end)
    end
    return list
end

local function Haystack(self, e, known)
    if self:IsVeiled(e.id, known) then
        local r = e.rumour
        return r and table.concat({ r.name, r.quip, r.when, r.prep, r.hint }, " ") or ""
    end
    local parts = { e.quip or "", e.good or "", e.bad or "", e.tip or "", e.base or "" }
    for _, m in ipairs(e.more or {}) do
        if m.lock == nil or known[m.lock] then table.insert(parts, m[1].." "..m[2]) end
    end
    return table.concat(parts, " ")
end

-- Every word must match. Title hits come first. Returns { {id=} | {faq=, q=} }
function DB:Search(query, known, limit)
    local words = {}
    for w in string.gmatch(string.lower(query or ""), "[%w']+") do table.insert(words, w) end
    if #words == 0 then return {} end
    local function Count(text)
        text = string.lower(text)
        for _, w in ipairs(words) do if not string.find(text, w, 1, true) then return false end end
        return true
    end
    local titles, bodies = {}, {}
    for _, id in ipairs(self.order) do
        local e, title = self.entries[id], self:Title(id, known)
        if Count(title) then table.insert(titles, { id = id })
        elseif Count(title.." "..Haystack(self, e, known)) then table.insert(bodies, { id = id }) end
    end
    for _, sec in ipairs(self.faq) do
        for i, qa in ipairs(sec.items) do
            if Count(qa[1]) then table.insert(titles, { faq = sec.id, q = i })
            elseif Count(qa[1].." "..qa[2]) then table.insert(bodies, { faq = sec.id, q = i }) end
        end
    end
    for _, r in ipairs(bodies) do table.insert(titles, r) end
    while #titles > (limit or 40) do table.remove(titles) end
    return titles
end

return DB
