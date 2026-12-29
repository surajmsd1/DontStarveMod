-- The narrator's book: contents and search on the left, a scrolling page on the right.
-- What a page says comes from guide/page.lua; this file only draws it.
local Screen = require "widgets/screen"
local Widget = require "widgets/widget"
local Image = require "widgets/image"
local ImageButton = require "widgets/imagebutton"
local TextButton = require "widgets/textbutton"
local TrueScrollArea = require "widgets/truescrollarea"
local TEMPLATES = require "widgets/redux/templates"
local L = require "widgets/guidelayout"
local Page = require "guide/page"

local BOOK_W, BOOK_H = 1120, 680
local LIST_X, LIST_W, LIST_H = -500, 270, 510      -- left column: left edge, width, height of the scrolling part
local PAGE_X, PAGE_W, PAGE_H = -168, 610, 560      -- right page, same
local ROW_H = 38

-- guide: { db=, facts=, brain=, config=, pearl=, RequestPearl=fn }
local GuideScreen = Class(Screen, function(self, guide, start)
    Screen._ctor(self, "GuideScreen")
    self.guide = guide
    self.known = guide.brain:Known()
    self.history, self.peeked = {}, {}

    self.black = self:AddChild(ImageButton("images/global.xml", "square.tex"))
    self.black.scale_on_focus, self.black.move_on_click = false, false
    self.black.image:SetVRegPoint(ANCHOR_MIDDLE)
    self.black.image:SetHRegPoint(ANCHOR_MIDDLE)
    self.black.image:SetVAnchor(ANCHOR_MIDDLE)
    self.black.image:SetHAnchor(ANCHOR_MIDDLE)
    self.black.image:SetScaleMode(SCALEMODE_FILLSCREEN)
    self.black.image:SetTint(0, 0, 0, .65)
    self.black:SetOnClick(function() self:Close() end)

    self.root = self:AddChild(Widget("root"))
    self.root:SetVAnchor(ANCHOR_MIDDLE)
    self.root:SetHAnchor(ANCHOR_MIDDLE)
    self.root:SetScaleMode(SCALEMODE_PROPORTIONAL)

    L.Pic(self.root, L.UI, "cover.tex", 0, 0, BOOK_W, BOOK_H)
    L.Pic(self.root, L.UI, "page.tex", LIST_X + LIST_W / 2 + 10, 0, LIST_W + 60, BOOK_H - 40)
    L.Pic(self.root, L.UI, "page.tex", PAGE_X + PAGE_W / 2 + 10, 0, PAGE_W + 90, BOOK_H - 40)

    self.search = self.root:AddChild(TEMPLATES.StandardSingleLineTextEntry("", LIST_W, 38, CHATFONT, 24, "Look something up"))
    self.search:SetPosition(LIST_X + LIST_W / 2, BOOK_H / 2 - 62)
    self.search.textbox:SetTextLengthLimit(40)
    self.search.textbox.OnTextInputted = function() self.pendingsearch = self.search.textbox:GetString() end

    self.close = self.root:AddChild(ImageButton("images/global_redux.xml", "close.tex"))
    self.close:SetPosition(BOOK_W / 2 - 34, BOOK_H / 2 - 32)
    self.close:ForceImageSize(34, 34)
    self.close:SetOnClick(function() self:Close() end)

    self.back = self.root:AddChild(ImageButton(L.UI, "tab.tex", "tab_on.tex"))
    self.back:SetPosition(PAGE_X + 48, BOOK_H / 2 - 44)
    self.back:ForceImageSize(96, 32)
    self.back.scale_on_focus = false
    self.back:SetFont(CHATFONT)
    self.back:SetTextSize(20)
    self.back:SetText("Back")
    self.back:SetTextColour(L.Colour("INK"))
    self.back:SetTextFocusColour(L.Colour("INK"))
    self.back:SetOnClick(function() self:Later(function() self:GoBack() end) end)

    self:ShowContents()
    self:Open(start or { faq = "faq_now" })
    self.default_focus = self.search
end)

-- Pages are rebuilt from inside their own buttons' clicks, so the rebuild waits until the click is over.
function GuideScreen:Later(fn) self.pending = fn end

function GuideScreen:OnUpdate(dt)
    if self.pending ~= nil then
        local fn = self.pending
        self.pending = nil
        fn()
    end
    if self.pendingsearch ~= nil then
        local query = self.pendingsearch
        self.pendingsearch = nil
        if string.len(query) >= 2 then self:ShowResults(query) else self:ShowContents() end
    end
    if self.pearlversion ~= self.guide.pearl and self.where ~= nil and self.where.id == "pearl" then
        self:Render()
    end
end

-- Left column ---------------------------------------------------------------------------------

-- rows: { {label=, icon=, sub=, faded=, fn=, head=} }
function GuideScreen:FillList(rows)
    if self.list ~= nil then self.list:Kill() end
    local content, y = Widget("list"), 0
    for _, r in ipairs(rows) do
        if r.head ~= nil then
            local _, h = L.Text(content, HEADERFONT, 22, r.head, 4, y - 8, LIST_W - 8, "FADED")
            y = y - h - 14
        else
            local b = content:AddChild(ImageButton(L.UI, "tab.tex", "tab_on.tex"))
            b:ForceImageSize(LIST_W, ROW_H)
            b.scale_on_focus, b.move_on_click = false, false
            b:SetPosition(LIST_W / 2, y - ROW_H / 2)
            b:SetOnClick(function() self:Later(r.fn) end)
            local x = 14
            if r.icon ~= nil then L.Icon(b, r.icon, -LIST_W / 2 + 22, 0, 26):SetClickable(false); x = 40 end
            local t = b:AddChild(require("widgets/text")(CHATFONT, 21))
            t:SetHAlign(ANCHOR_LEFT)
            t:SetTruncatedString(r.label, LIST_W - x - (r.sub ~= nil and 62 or 12), nil, true)
            t:SetColour(L.Colour(r.faded and "FADED" or "INK"))
            t:SetPosition(-LIST_W / 2 + x + t:GetRegionSize() / 2, 0)
            if r.sub ~= nil then
                local s = b:AddChild(require("widgets/text")(CHATFONT, 17, r.sub))
                s:SetColour(L.Colour("FADED"))
                s:SetPosition(LIST_W / 2 - 14 - s:GetRegionSize() / 2, 0)
            end
            y = y - ROW_H - 3
        end
    end
    self.list = self.root:AddChild(self:Scroller(content, LIST_W, LIST_H, -y))
    self.list:SetPosition(LIST_X, -28)
end

-- content's own origin is its top left corner
function GuideScreen:Scroller(content, width, height, contentheight)
    return TrueScrollArea(
        { widget = content, offset = { x = 0, y = height / 2 }, size = { width = width, height = contentheight + 10 } },
        { x = -4, y = -height / 2, width = width + 8, height = height },
        { scroll_per_click = 60, h_offset = -6 })
end

function GuideScreen:ShowContents()
    local db, rows = self.guide.db, {}
    for _, sec in ipairs(db.faq) do
        table.insert(rows, { label = sec.title, icon = "book", fn = function() self:Open({ faq = sec.id }) end })
    end
    table.insert(rows, { head = "Everything else" })
    for _, cat in ipairs(db.CATEGORIES) do
        local ids, seen = db:InCategory(cat.id), 0
        for _, id in ipairs(ids) do if self.known[id] or db:Get(id).book then seen = seen + 1 end end
        table.insert(rows, { label = cat.name, sub = seen.."/"..#ids, fn = function() self:ShowCategory(cat) end })
    end
    self:FillList(rows)
end

function GuideScreen:EntryRow(id)
    local db = self.guide.db
    local veiled = db:IsVeiled(id, self.known)
    return { label = db:Title(id, self.known), icon = veiled and "locked" or (self.known[id] and "tick" or nil), faded = not self.known[id],
        fn = function() self:Open({ id = id }) end }
end

function GuideScreen:ShowCategory(cat)
    local db, rows = self.guide.db, { { label = "All chapters", icon = "book", fn = function() self:ShowContents() end }, { head = cat.name } }
    local ids = db:InCategory(cat.id)
    if cat.id ~= "boss" and cat.id ~= "handbook" and cat.id ~= "basics" then
        table.sort(ids, function(a, b) -- known ones first, then by name
            local ka, kb = self.known[a] and 0 or 1, self.known[b] and 0 or 1
            if ka ~= kb then return ka < kb end
            return db:Title(a, self.known)..a < db:Title(b, self.known)..b
        end)
    end
    for _, id in ipairs(ids) do table.insert(rows, self:EntryRow(id)) end
    self:FillList(rows)
end

function GuideScreen:ShowResults(query)
    local db = self.guide.db
    local rows = { { label = "All chapters", icon = "book", fn = function() self.search.textbox:SetString(""); self:ShowContents() end } }
    local results = db:Search(query, self.known)
    table.insert(rows, { head = #results == 0 and "Nothing. How mysterious." or "Found "..#results })
    for _, r in ipairs(results) do
        if r.id ~= nil then
            table.insert(rows, self:EntryRow(r.id))
        else
            for _, sec in ipairs(db.faq) do
                if sec.id == r.faq then
                    table.insert(rows, { label = sec.items[r.q][1], icon = "book", fn = function() self:Open({ faq = r.faq }) end })
                end
            end
        end
    end
    self:FillList(rows)
end

-- Right page ----------------------------------------------------------------------------------

function GuideScreen:Open(where)
    if self.where ~= nil then table.insert(self.history, self.where) end
    self.where = where
    if where.id == "pearl" then self.guide.RequestPearl() end
    self:Render()
end

function GuideScreen:GoBack()
    if #self.history > 0 then
        self.where = table.remove(self.history)
        self:Render()
    end
end

function GuideScreen:Link(parent, label, x, y, fn)
    local b = parent:AddChild(TextButton())
    b:SetFont(CHATFONT)
    b:SetTextSize(21)
    b:SetText(label)
    b:SetTextColour(L.Colour("LINK"))
    b:SetTextFocusColour(L.Colour("BAD"))
    b:SetOnClick(function() self:Later(fn) end)
    local w = b.text:GetRegionSize()
    b:SetPosition(x + w / 2, y - 13)
    return w
end

local Draw = {} -- one drawing function per block kind; each returns the height it used

function Draw.title(self, c, y, b)
    local _, h = L.Text(c, HEADERFONT, 38, b[2], 0, y, PAGE_W - 110)
    return math.max(h, 44) + 2
end
function Draw.quip(self, c, y, b)
    local _, h = L.Text(c, CHATFONT, 24, b[2], 0, y, PAGE_W - 110, "FADED")
    return h + 14
end
local function IconRow(icon, colour)
    return function(self, c, y, b)
        L.Icon(c, icon, 20, y - 17, 36)
        local _, h = L.Text(c, CHATFONT, 24, b[2], 50, y, PAGE_W - 56, colour)
        return math.max(h, 36) + 10
    end
end
Draw.good, Draw.bad = IconRow("good", "GOOD"), IconRow("bad", "BAD")
function Draw.label(self, c, y, b)
    L.Icon(c, "tip", 20, y - 15, 32)
    local _, h1 = L.Text(c, HEADERFONT, 22, b[2], 50, y, PAGE_W - 56)
    local _, h2 = L.Text(c, CHATFONT, 23, b[3], 50, y - h1 - 1, PAGE_W - 56)
    return h1 + h2 + 12
end
function Draw.head(self, c, y, b)
    local _, h = L.Text(c, HEADERFONT, 25, b[2], 0, y - 10, PAGE_W)
    return h + 13
end
function Draw.text(self, c, y, b)
    local _, h = L.Text(c, CHATFONT, 22, b[2], 0, y, PAGE_W - 6)
    return h + 8
end
function Draw.redacted(self, c, y, b)
    L.Icon(c, "locked", 26, y - 20, 50)
    local _, h = L.Text(c, CHATFONT, 22, b[2], 62, y - 8, PAGE_W - 70, "FADED")
    return math.max(h + 8, 44) + 6
end
function Draw.row(self, c, y, b)
    local _, h1 = L.Text(c, CHATFONT, 20, b[2], 4, y, 170, b[3] == "" and "INK" or "FADED")
    local _, h2 = L.Text(c, CHATFONT, 20, b[3], 180, y, PAGE_W - 186)
    return math.max(h1, h2 or 0) + 3
end
function Draw.sketch(self, c, y, b)
    L.Pic(c, L.SKETCHES, (b[3] and "veil_" or "boss_")..b[2]..".tex", PAGE_W / 2, y - 125, 250)
    return 258
end
function Draw.veil(self, c, y, b)
    local id = b[2]
    self:Link(c, "I can't stand it. Tell me anyway.", 0, y - 6, function() self.peeked[id] = true; self:Render() end)
    return 40
end
function Draw.links(self, c, y, b)
    local x, top = 0, y
    for _, id in ipairs(b[2]) do
        local label, where = nil, { id = id }
        for _, sec in ipairs(self.guide.db.faq) do if sec.id == id then label, where = sec.title, { faq = id } end end
        label = label or self.guide.db:Title(id, self.known)
        if x > PAGE_W - 170 then x, y = 0, y - 30 end
        x = x + self:Link(c, label, x, y, function() self:Open(where) end) + 26
    end
    return top - y + 34
end
function Draw.tracker(self, c, y)
    local level, done = Page.ParsePearl(self.guide.pearl)
    if level == nil then
        local str = self.guide.pearl == "none" and "She isn't in this part of the world. Ask again from the surface." or "Asking her..."
        local _, h = L.Text(c, CHATFONT, 22, str, 0, y - 4, PAGE_W, "FADED")
        return h + 12
    end
    local used = Draw.head(self, c, y, { "head", "Friendship "..level.." of 10" })
    for i, task in ipairs(Page.PEARL) do
        local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
        local x, ty = col * PAGE_W / 2, y - used - row * 30
        L.Icon(c, done[task[1]] and "tick" or "box", x + 12, ty - 13, 22)
        L.Text(c, CHATFONT, 21, task[2], x + 32, ty, PAGE_W / 2 - 40, done[task[1]] and "FADED" or "INK")
    end
    return used + math.ceil(#Page.PEARL / 2) * 30 + 8
end

function GuideScreen:Render()
    if self.page ~= nil then self.page:Kill() end
    self.pearlversion = self.guide.pearl
    local where, db = self.where, self.guide.db
    local blocks = where.faq ~= nil and Page.BuildFaq(db, where.faq)
        or Page.Build(db, self.guide.facts, where.id, self.known, self.peeked[where.id])

    local content, y = Widget("page"), 0
    if where.id ~= nil and not (db:IsVeiled(where.id, self.known) and not self.peeked[where.id]) then
        local e = db:Get(where.id)
        if e == nil or e.sketch == nil then
            L.PrefabPic(content, self.guide.facts, e ~= nil and #e.see > 0 and e.see or { where.id }, PAGE_W - 52, -48, 92)
        end
    end
    for _, b in ipairs(blocks) do y = y - Draw[b[1]](self, content, y, b) end

    self.page = self.root:AddChild(self:Scroller(content, PAGE_W, PAGE_H, -y))
    self.page:SetPosition(PAGE_X, -22)
    if #self.history > 0 then self.back:Show() else self.back:Hide() end
end

-- Closing -------------------------------------------------------------------------------------

function GuideScreen:Close()
    if not self.closing then
        self.closing = true
        TheFrontEnd:PopScreen(self)
    end
end

function GuideScreen:OnControl(control, down)
    if GuideScreen._base.OnControl(self, control, down) then return true end
    if not down and (control == CONTROL_CANCEL or control == CONTROL_MENU_BACK) then
        self:Close()
        return true
    end
end

function GuideScreen:OnRawKey(key, down)
    if GuideScreen._base.OnRawKey(self, key, down) then return true end
    if not down and key == self.guide.config.key and not self.search.textbox.editing then
        self:Close()
        return true
    end
end

return GuideScreen
