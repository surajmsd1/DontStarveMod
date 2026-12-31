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

-- Questions in plain words ("how do I beat the deerclops?"). Best matches first: { {title=, text=, answer=}, ... }
-- s: snapshot of the player's situation, used when they ask for help without saying with what.
local IDLE_WORDS = {}
for w in string.gmatch([[a an and any are as at be been but by can could did do does eat for from get give go going good got had has have help here how i if im i'm in into is it
    its kill know like make many me meaning more much my need no not now of on one or our out please should so some tell than that the them then there these they thing
    think this to up us use want was we were what what's whats when where which who why will with would you your about best way next find fight beat]], "%S+") do IDLE_WORDS[w] = true end
-- Said by someone who needs help but not with any thing in particular
local LOST_WORDS = { dying = true, die = true, died = true, dead = true, stuck = true, lost = true, survive = true, danger = true, wrong = true, stop = true, bored = true, today = true, tonight = true }
local MEANS = { insane = "sanity", crazy = "sanity", mad = "sanity", mind = "sanity", hp = "health", fridge = "icebox", chest = "treasurechest", cow = "beefalo", cows = "beefalo", wolves = "hound", dogs = "hound", dog = "hound" }

local function WordSet(text)
    local set = {}
    for w in string.gmatch(string.lower(text), "[%w']+") do
        set[w] = true
        if #w > 3 then set[string.gsub(w, "s$", "")] = true end
    end
    return set
end

function DB:Ask(question, s, limit)
    if self.askable == nil then -- word lists of every page and every FAQ answer, made once
        self.askable, self.howmany = {}, {}
        local function Add(title, body, item)
            item.title, item.tset, item.bset = title, WordSet(title.." "..(item.id or "")), WordSet(body)
            for w in pairs(item.bset) do self.howmany[w] = (self.howmany[w] or 0) + 1 end
            table.insert(self.askable, item)
        end
        for _, id in ipairs(self.order) do Add(self:RealTitle(id), Haystack(self, self.entries[id], setmetatable({}, { __index = function() return true end })), { id = id }) end
        for _, sec in ipairs(self.faq) do
            for _, qa in ipairs(sec.items) do Add(qa[1], qa[2], { text = qa[2] }) end
        end
    end
    local words = {}
    for w in string.gmatch(string.lower(question), "[%w']+") do
        w = MEANS[w] or w
        if not IDLE_WORDS[w] and not LOST_WORDS[w] then
            if #w > 3 then w = string.gsub(w, "s$", "") end
            table.insert(words, w)
        end
    end
    local found = {}
    for i, item in ipairs(self.askable) do
        local score, hits = 0, 0
        for _, w in ipairs(words) do
            if item.tset[w] then score, hits = score + (item.id == w and 11 or 6), hits + 1 end
            if item.bset[w] then score = score + 4 / (1 + math.log(self.howmany[w])) end
        end
        if hits > 0 then -- the closer the title is to just those words, the better
            local n = 0
            for w in string.gmatch(string.lower(item.title), "[%w']+") do if not IDLE_WORDS[w] then n = n + 1 end end
            score = score + 4 * hits / math.max(n, hits)
        end
        local e = item.id ~= nil and self.entries[item.id] or nil
        if #words == 0 and s ~= nil and e ~= nil and e.when ~= nil then
            local ok, now = pcall(e.when, s)
            if ok and now then score = score + e.pri / 8 end
        end
        if score > 1.5 then table.insert(found, { score = score, at = i, item = item, e = e }) end
    end
    table.sort(found, function(a, b) if a.score ~= b.score then return a.score > b.score end return a.at < b.at end)
    local out = {}
    for i = 1, math.min(limit or 4, #found) do
        local f = found[i]
        local text, answer = f.item.text, f.item.text
        if f.e ~= nil then
            text = Haystack(self, f.e, setmetatable({}, { __index = function() return true end }))
            answer = table.concat({ f.e.good, f.e.bad, f.e.tip }, " ")
        end
        table.insert(out, { title = f.item.title, text = string.sub(text, 1, 1500), answer = f.item.title..". "..answer })
    end
    return out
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
