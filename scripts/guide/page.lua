-- Turns an entry into content: a short card, or the blocks of a full page.
-- The game screen and the preview both draw exactly these blocks, so they always agree.
local Page = {}

-- block kinds: title, photo{id,veiled,big}, quip, good, bad, label{label,text}, head, text, redacted, row{label,text}, links{ids}, veil, tracker
local function RedactLine(db, id) -- same entry always gets the same line
    local n = 0
    for i = 1, #id do n = n + string.byte(id, i) end
    return db.lines.redacted[n % #db.lines.redacted + 1]
end

-- Cuts a paragraph at sentence ends into pieces short enough to say in one go.
local BREATH = 125 -- characters
function Page.Sentences(text)
    local list, cur = {}, nil
    for piece in string.gmatch(text.." ", "(.-[%.!%?:]+[\"'%)]*)%s+") do
        if cur ~= nil and #cur + #piece < BREATH then cur = cur.." "..piece
        else
            if cur ~= nil then table.insert(list, cur) end
            cur = piece
        end
    end
    local said = 0
    for _, l in ipairs(list) do said = said + #l + 1 end
    if cur ~= nil then said = said + #cur + 1 end
    local rest = string.match(string.sub(text, said + 1), "^%s*(.-)%s*$") -- what follows the last full stop
    if cur ~= nil then table.insert(list, cur) end
    if rest ~= "" then table.insert(list, rest) end
    return list
end

-- What the narrator says out loud, one after the other: { { {style, text}, ... }, ... }
-- card: { musing= } or { id=, inspect=, urgent=, again= }. `known` unlocks the secret parts, `extra` = how many lines may follow the first three.
function Page.Lines(db, card, known, extra)
    local beats = {}
    local function Say(title, style, text)
        for _, piece in ipairs(Page.Sentences(text)) do
            table.insert(beats, { title ~= nil and { "title", title } or nil, { style, piece } })
            if title == nil then beats[#beats] = { { style, piece } } end
        end
    end
    if card.musing ~= nil then Say(nil, "say", card.musing) return beats end

    local e = db:Get(card.id)
    local title = db:Title(card.id, known)
    for _, l in ipairs({ { "say", e.quip }, { "good", e.good }, { "bad", e.bad } }) do
        table.insert(beats, { { "title", title }, l })
    end
    if card.inspect then extra = math.max(extra, 6) elseif card.urgent or card.again then extra = 0 end -- danger and repeats stay short
    local last = #beats + extra
    if e.tip ~= nil and extra > 0 then Say(title, "tip", e.tip) end
    for _, m in ipairs(e.more or {}) do
        if #beats >= last then break end
        if m.lock == nil or known[m.lock] then Say(m[1], "tip", m[2]) end
    end
    while #beats > math.max(last, 3) do table.remove(beats) end
    return beats
end

-- Adds the small print: news = a line about who found it, key = how to open the page.
function Page.Beats(lines, news, key)
    if news ~= nil then table.insert(lines[1], 1, { "news", news }) end
    if key ~= nil then table.insert(lines[#lines], { "key", key }) end
    return lines
end

-- A giant nobody has met: rumour only. `peek` = the reader chose to be told.
local function Rumour(db, e)
    local r = e.rumour
    return {
        { "photo", e.id, true, true }, { "title", r.name }, { "quip", r.quip },
        { "label", "When", r.when }, { "label", "Bring", r.prep }, { "label", "A hint", r.hint },
        { "redacted", RedactLine(db, e.id) }, { "veil", e.id },
    }
end

function Page.Build(db, facts, id, known, peek)
    local e = db:Get(id)
    if e == nil then
        return { { "title", db:RealTitle(id) }, { "text", "Nothing written here. Yet." } }
    elseif db:IsVeiled(id, known) and not peek then
        if e.rumour ~= nil then return Rumour(db, e) end
        return { { "title", "???" }, { "redacted", RedactLine(db, id) }, { "veil", id } }
    end

    local blocks = {}
    local function Add(...) table.insert(blocks, { ... }) end
    Add("photo", id, false, e.cat == "boss")
    Add("title", e.title or db:RealTitle(id))
    Add("quip", e.quip)
    Add("good", e.good)
    Add("bad", e.bad)
    if e.tip ~= nil then Add("label", "What to do", e.tip) end
    if e.base ~= nil then Add("label", "Where to live", e.base) end
    if e.when_met ~= nil then Add("label", "When", e.when_met) end
    if e.tracker ~= nil then Add("tracker", e.tracker) end
    for _, m in ipairs(e.more or {}) do
        Add("head", m[1])
        if m.lock ~= nil and not known[m.lock] and not peek then Add("redacted", RedactLine(db, m.lock))
        else Add("text", m[2]) end
    end

    -- numbers for the things this page is about
    local prefabs, shown = e.see, 0
    for _, prefab in ipairs(prefabs) do
        local rows = facts:Rows(prefab)
        if #rows > 0 and shown < 6 then
            if shown == 0 then Add("head", "The numbers") end
            shown = shown + 1
            if #prefabs > 1 then Add("row", facts:Name(prefab), "") end
            for _, r in ipairs(rows) do Add("row", r[1], r[2]) end
        end
    end
    local used, had = {}, {}
    for _, prefab in ipairs(prefabs) do
        for _, name in ipairs(facts:UsedIn(prefab)) do
            if not had[name] and #used < 14 then had[name] = true; table.insert(used, name) end
        end
    end
    if #used > 0 then Add("head", "Goes into"); Add("text", table.concat(used, ", ")..".") end
    if e.see_also ~= nil then Add("head", "See also"); Add("links", e.see_also) end
    return blocks
end

function Page.BuildFaq(db, faqid)
    for _, sec in ipairs(db.faq) do
        if sec.id == faqid then
            local blocks = { { "title", sec.title }, { "quip", sec.quip } }
            for _, qa in ipairs(sec.items) do
                table.insert(blocks, { "head", qa[1] })
                table.insert(blocks, { "text", qa[2] })
            end
            return blocks
        end
    end
end

-- Pearl's favours, in the order the game numbers them (13 does not exist).
Page.PEARL = {
    { 1, "House, part 1" }, { 2, "House, part 2" }, { 3, "House, part 3" }, { 4, "10 flowers by the house" }, { 5, "Clear the sunken junk" },
    { 6, "8 bushes that bear" }, { 7, "Fill the drying racks" }, { 8, "A heavy fish" }, { 9, "Remove the lureplant" }, { 10, "Umbrella in the rain" },
    { 11, "Puffy Vest in the snow" }, { 12, "Flower Salad in summer" }, { 14, "Winter fish" }, { 15, "Summer fish" }, { 16, "Spring fish" },
    { 17, "Autumn fish" }, { 18, "Make her a chair" },
}

-- "level|1,4,6" from the server -> level, set. "none" = not in this shard.
function Page.ParsePearl(str)
    local level, list = string.match(str or "", "^(%d+)|([%d,]*)$")
    if level == nil then return nil end
    local done = {}
    for n in string.gmatch(list, "%d+") do done[tonumber(n)] = true end
    return tonumber(level), done
end

return Page
