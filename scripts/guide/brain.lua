-- Decides what the narrator says next. Pure logic: time, a snapshot and a list of sights go in,
-- a card comes out. The game (guide_main.lua) and the tests both drive this same file.
--
-- snapshot s: t (s since spawn), day, phase, dayfrac, season, daysleft, cave, road, tile, indark, hitbydark,
--   hunger/health/sanity (0..1), lunar, temp, moisture, raining, fullmoon, ghost, character, friends, boat,
--   hits, freeslots, backpack, houndwarning
-- sights: { {id=, dist=, held=bool}, ... }
local Page = require "guide/page"
local Brain = {}
Brain.__index = Brain

Brain.URGENT = 90          -- at or above: may interrupt a calmer card, and speaks during a fight
local HELD_BONUS = 8       -- holding a thing beats merely seeing one
local SHARED_BONUS = 4
local SHARED_LIFETIME = 90
local HUSH_AFTER_HIT = 4
local MIN_READ = 3         -- a card cut off earlier than this comes back later

Brain.PACE = { -- gap between cards, and between idle remarks
    all  = { gap = 1.5, musing = 110 },
    calm = { gap = 12,  musing = 150 },
    rare = { gap = 45,  musing = 300 },
}
Brain.EXTRA = { short = 0, more = 3 } -- lines that may follow the quip, the good and the bad

function Brain.New(db, save, opts)
    opts = opts or {}
    save.seen = save.seen or {}
    return setmetatable({
        db = db, save = save, rand = opts.random or math.random,
        pace = Brain.PACE[opts.pace or "all"] or Brain.PACE.all,
        extra = Brain.EXTRA[opts.talk or "more"] or Brain.EXTRA.more,
        current = nil, ends = 0, nextat = 0, lastmusing = 0, lasthit = -1000,
        shownat = {}, shared = {}, usedmusings = {}, repeatafter = {},
    }, Brain)
end

function Brain:Known() return self.save.seen end

local function Words(str)
    local _, n = string.gsub(str or "", "%S+", "")
    return n
end
-- Works out what is said on this card and how long that takes.
function Brain:Speak(now, card)
    card.lines = Page.Lines(self.db, card, self.save.seen, self.extra)
    local n = 0
    for _, beat in ipairs(card.lines) do n = n + Words(beat[#beat][2]) end
    self.current, self.ends = card, now + math.max(5, 2 + #card.lines * .5 + n / 3.3)
    return card
end

function Brain:Learn(id)
    if self.db:Get(id) == nil or self.save.seen[id] then return false end
    self.save.seen[id] = true
    self.save.dirty = true
    return true
end

function Brain:Hit(now) self.lasthit = now end

-- A friend found something: queue it for us, unless we know it already.
function Brain:Share(id, who, now)
    if self.db:Get(id) ~= nil and not self.save.seen[id] then
        self.shared[id] = { who = who, untiltime = now + SHARED_LIFETIME }
    end
end

local function Eligible(self, id, now)
    local e = self.db:Get(id)
    if e == nil or e.book then return false end
    if not self.save.seen[id] then return true end
    return e.again ~= nil and now - (self.shownat[id] or -1e9) >= e.again
end

function Brain:Best(now, s, sights)
    local best
    local function Consider(id, pri, dist, who)
        if not Eligible(self, id, now) then return end
        if best == nil or pri > best.pri or (pri == best.pri and dist < best.dist) then
            best = { id = id, pri = pri, dist = dist, who = who }
        end
    end
    for _, id in ipairs(self.db.conditions) do
        local e = self.db:Get(id)
        if Eligible(self, id, now) and e.when(s) then Consider(id, e.pri, 0) end
    end
    if s.tile ~= nil and self.db.bytile[s.tile] ~= nil then
        local id = self.db.bytile[s.tile]
        Consider(id, self.db:Get(id).pri, 0)
    end
    for _, sight in ipairs(sights) do
        local e = self.db:Get(sight.id)
        if e ~= nil then Consider(sight.id, e.pri + (sight.held and HELD_BONUS or 0), sight.dist or 0) end
    end
    for id, share in pairs(self.shared) do
        if now > share.untiltime or self.save.seen[id] then self.shared[id] = nil
        else Consider(id, self.db:Get(id).pri + SHARED_BONUS, 0, share.who) end
    end
    return best
end

function Brain:Musing(s)
    local pool = {}
    for i, m in ipairs(self.db.musings) do
        if not self.usedmusings[i] and (m.when == nil or m.when(s)) then
            table.insert(pool, i)
            if m.when ~= nil then table.insert(pool, i); table.insert(pool, i) end -- fitting lines come up more
        end
    end
    if #pool == 0 then self.usedmusings = {}; return nil end
    local pick = pool[self.rand(#pool)]
    self.usedmusings[pick] = true
    return self.db.musings[pick][1]
end

-- Returns: "show", card  |  "hide"  |  nil (nothing changes)
function Brain:Update(now, s, sights)
    local cur = self.current
    local fighting = now - self.lasthit < HUSH_AFTER_HIT
    if cur ~= nil and now >= self.ends then
        self.current, self.nextat = nil, now + self.pace.gap
        return "hide"
    end

    if cur ~= nil then
        if cur.pri >= Brain.URGENT then return nil end
        local best = self:Best(now, s, sights)
        if best == nil or best.pri < Brain.URGENT then return nil end
        if cur.id ~= nil and now - cur.start < MIN_READ then
            self.save.seen[cur.id] = nil -- barely read: let it come back
        end
        return "show", self:Start(now, best)
    end

    local best = self:Best(now, s, sights)
    if best ~= nil and (best.pri >= Brain.URGENT or (now >= self.nextat and not fighting)) then
        return "show", self:Start(now, best)
    end
    -- idle remarks fill the silence only when there is nothing left to teach here
    if best == nil and not fighting and not s.ghost and now >= self.nextat and s.t > 60
        and now - math.max(self.lastmusing, self.nextat) >= self.pace.musing then
        self.lastmusing = now
        local text = self:Musing(s)
        if text ~= nil then
            return "show", self:Speak(now, { musing = text, pri = 0, start = now })
        end
    end
end

function Brain:Start(now, best)
    local e = self.db:Get(best.id)
    local first = not self.save.seen[best.id]
    self:Learn(best.id)
    self.shared[best.id] = nil
    self.shownat[best.id] = now
    return self:Speak(now, { id = best.id, pri = best.pri, start = now, who = best.who, first = first, again = not first,
        urgent = best.pri >= Brain.URGENT, announce = first and e.party and best.who == nil or nil })
end

-- Player examined something: show its bigger card right away.
function Brain:Inspect(now, id)
    local e = self.db:Get(id)
    if e == nil then return nil end
    self:Learn(id)
    self.shownat[id] = now
    return self:Speak(now, { id = id, pri = Brain.URGENT, start = now, inspect = true })
end

-- A remark about something that just happened. Waits for nobody, but never talks over a warning.
-- An answer to a question (answer = true) does: someone is waiting for it.
function Brain:Say(now, text, answer)
    if not answer and self.current ~= nil and self.current.pri >= Brain.URGENT then return nil end
    return self:Speak(now, { musing = text, pri = answer and Brain.URGENT or 60, start = now })
end

function Brain:Dismiss(now)
    if self.current ~= nil then self.current, self.nextat = nil, now + self.pace.gap end
end

return Brain
