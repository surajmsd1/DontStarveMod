-- The narrator's book: contents and search on the left, a scrolling page on the right.
-- Dressed like the game's own Scrapbook: its window, its scraps of paper, its photographs.
-- What a page says comes from guide/page.lua; this file only draws it.
local Screen = require "widgets/screen"
local Widget = require "widgets/widget"
local ImageButton = require "widgets/imagebutton"
local Text = require "widgets/text"
local TextButton = require "widgets/textbutton"
local TrueScrollArea = require "widgets/truescrollarea"
local TEMPLATES = require "widgets/redux/templates"
local L = require "widgets/guidelayout"
local Page = require "guide/page"

local BOOK_W, BOOK_H = 1030, 570
local LIST_X, LIST_W, LIST_H = -502, 278, 484      -- left column: left edge, width, height of the scrolling part
local PAGE_X, PAGE_W, PAGE_H = -186, 666, 530      -- right page, same
local ROW_H = 40
local PHOTO_W, PHOTO_H = 206, 186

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
    self.black.image:SetTint(0, 0, 0, .7)
    self.black:SetOnClick(function() self:Close() end)

    self.root = self:AddChild(Widget("root"))
    self.root:SetVAnchor(ANCHOR_MIDDLE)
    self.root:SetHAnchor(ANCHOR_MIDDLE)
    self.root:SetScaleMode(SCALEMODE_PROPORTIONAL)

    self.root:AddChild(TEMPLATES.RectangleWindow(BOOK_W, BOOK_H)):SetBackgroundTint(.1, .08, .06, .94)

    self.search = self.root:AddChild(TEMPLATES.StandardSingleLineTextEntry("", LIST_W, 38, CHATFONT, 24, "Look something up"))
    self.search:SetPosition(LIST_X + LIST_W / 2, BOOK_H / 2 - 24)
    self.search.textbox:SetTextLengthLimit(40)
    self.search.textbox.OnTextInputted = function() self.pendingsearch = self.search.textbox:GetString() end

    self.close = self.root:AddChild(ImageButton("images/global_redux.xml", "close.tex"))
    self.close:SetPosition(BOOK_W / 2 - 4, BOOK_H / 2 - 4)
    self.close:ForceImageSize(34, 34)
    self.close:SetOnClick(function() self:Close() end)

    self.back = self:Link(self.root, "< Back", PAGE_X, -BOOK_H / 2 + 14, function() self:GoBack() end)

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

-- rows: { {label=, pic=, dark=, sub=, faded=, fn=} or {head=} }
function GuideScreen:FillList(rows)
    if self.list ~= nil then self.list:Kill() end
    local content, y = Widget("list"), 0
    for _, r in ipairs(rows) do
        if r.head ~= nil then
            local _, h = L.Text(content, HEADERFONT, 23, r.head, 6, y - 10, LIST_W - 12, "GOLD")
            y = y - h - 16
        else
            local b = content:AddChild(ImageButton("images/global.xml", "square.tex")) -- the same rows as the game's Scrapbook
            b:SetImageNormalColour(1, 1, 1, 0)
            b:SetImageFocusColour(1, 1, 1, .2)
            b:ForceImageSize(LIST_W, ROW_H)
            b.scale_on_focus, b.move_on_click = false, false
            b:SetPosition(LIST_W / 2, y - ROW_H / 2)
            b:SetOnClick(function() self:Later(r.fn) end)
            local x = 10
            if r.pic ~= nil then
                x = 48
                if r.dark then L.Pic(b, L.SCRAPBOOK, "inv_item_background.tex", -LIST_W / 2 + 24, 0, 36) end
                if r.pic.avatar ~= nil then L.Pic(b, L.AVATARS, "avatar_"..r.pic.avatar..".tex", -LIST_W / 2 + 24, 0, 34)
                else L.PrefabPic(b, self.guide.facts, r.pic.prefabs, -LIST_W / 2 + 24, 0, 34, r.dark) end
            end
            local t = b:AddChild(Text(CHATFONT, 23))
            t:SetHAlign(ANCHOR_LEFT)
            t:SetTruncatedString(r.label, LIST_W - x - (r.sub ~= nil and 66 or 8), nil, true)
            t:SetColour(L.Colour(r.faded and "FADED" or "PLAIN"))
            t:SetPosition(-LIST_W / 2 + x + t:GetRegionSize() / 2, 0)
            if r.sub ~= nil then
                local s = b:AddChild(Text(CHATFONT, 18, r.sub))
                s:SetColour(L.Colour("FADED"))
                s:SetPosition(LIST_W / 2 - 10 - s:GetRegionSize() / 2, 0)
            end
            y = y - ROW_H - 1
        end
    end
    self.list = self.root:AddChild(self:Scroller(content, LIST_W, LIST_H, -y))
    self.list:SetPosition(LIST_X, -24)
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
        table.insert(rows, { label = sec.title, pic = db:Picture(sec.id), fn = function() self:Open({ faq = sec.id }) end })
    end
    table.insert(rows, { head = "Everything else" })
    for _, cat in ipairs(db.CATEGORIES) do
        local ids, seen = db:InCategory(cat.id), 0
        for _, id in ipairs(ids) do if self.known[id] or db:Get(id).book then seen = seen + 1 end end
        table.insert(rows, { label = cat.name, pic = db:Picture(cat.id), sub = seen.."/"..#ids, fn = function() self:ShowCategory(cat) end })
    end
    self:FillList(rows)
end

function GuideScreen:EntryRow(id)
    local db = self.guide.db
    local veiled = db:IsVeiled(id, self.known)
    return { label = db:Title(id, self.known), pic = db:Picture(id), dark = veiled, faded = not self.known[id],
        fn = function() self:Open({ id = id }) end }
end

function GuideScreen:ShowCategory(cat)
    local db, rows = self.guide.db, { { label = "< All chapters", fn = function() self:ShowContents() end }, { head = cat.name } }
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
    local rows = { { label = "< All chapters", fn = function() self.search.textbox:SetString(""); self:ShowContents() end } }
    local results = db:Search(query, self.known)
    table.insert(rows, { head = #results == 0 and "Nothing. How mysterious." or "Found "..#results })
    for _, r in ipairs(results) do
        if r.id ~= nil then
            table.insert(rows, self:EntryRow(r.id))
        else
            for _, sec in ipairs(db.faq) do
                if sec.id == r.faq then
                    table.insert(rows, { label = sec.items[r.q][1], pic = db:Picture(sec.id), fn = function() self:Open({ faq = r.faq }) end })
                end
            end
        end
    end
    self:FillList(rows)
end

-- Right page ----------------------------------------------------------------------------------

function GuideScreen:Open(where)
    if self.where ~= nil then TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/scrapbook_pageflip") end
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
    b:SetTextSize(24)
    b:SetText(label)
    b:SetTextColour(L.Colour("LINK"))
    b:SetTextFocusColour(L.Colour("PLAIN"))
    b:SetOnClick(function() self:Later(fn) end)
    local w = b.text:GetRegionSize()
    b:SetPosition(x + w / 2, y - 13)
    return b, w
end

local Draw = {} -- one drawing function per block kind; each returns the height it used
-- A photo in the corner leaves less room beside it: Width() is what's left at that height.
local function Width(self, y) return y > (self.photobottom or 0) and PAGE_W - PHOTO_W - 30 or PAGE_W end

function Draw.photo(self, c, y, b)
    local what, veiled = self.guide.db:Picture(b[2]), b[3]
    self.photobottom = nil
    if what == nil then return 0 end
    if b[4] then -- giants get the middle of the page
        return L.Photo(c, self.guide.facts, what, PAGE_W / 2, y - 142, 340, 250, veiled) ~= nil and 284 or 0
    end
    if L.Photo(c, self.guide.facts, what, PAGE_W - PHOTO_W / 2 - 12, y - PHOTO_H / 2 - 14, PHOTO_W, PHOTO_H, veiled) ~= nil then
        self.photobottom = y - PHOTO_H - 28
    end
    return 0
end
function Draw.title(self, c, y, b)
    local _, h = L.Text(c, HEADERFONT, 40, b[2], 0, y - 4, Width(self, y), "GOLD")
    return h + 14
end
function Draw.quip(self, c, y, b)
    local used = L.Note(c, CHATFONT, 26, b[2], 0, y, Width(self, y)) + 16
    return self.photobottom ~= nil and math.max(used, y - self.photobottom) or used
end
local function Marked(label, colour)
    return function(self, c, y, b)
        L.Text(c, HEADERFONT, 24, label, 0, y - 1, 60, colour)
        local _, h = L.Text(c, CHATFONT, 26, b[2], 62, y, PAGE_W - 68, colour)
        return h + 9
    end
end
Draw.good, Draw.bad = Marked("Good", "GOOD"), Marked("Bad", "BAD")
function Draw.label(self, c, y, b)
    local _, h1 = L.Text(c, HEADERFONT, 25, b[2], 0, y - 8, PAGE_W, "GOLD")
    local _, h2 = L.Text(c, CHATFONT, 25, b[3], 0, y - 8 - h1, PAGE_W - 6)
    return h1 + h2 + 14
end
function Draw.head(self, c, y, b)
    local _, h = L.Text(c, HEADERFONT, 25, b[2], 0, y - 12, PAGE_W, "GOLD")
    return h + 14
end
function Draw.text(self, c, y, b)
    local _, h = L.Text(c, CHATFONT, 24, b[2], 0, y, PAGE_W - 6)
    return h + 8
end
function Draw.redacted(self, c, y, b)
    return L.Note(c, CHATFONT, 25, b[2], 0, y - 8, Width(self, y)) + 24
end
function Draw.row(self, c, y, b)
    local _, h1 = L.Text(c, CHATFONT, 22, b[2], 4, y, 170, b[3] == "" and "PLAIN" or "FADED")
    local _, h2 = L.Text(c, CHATFONT, 22, b[3], 180, y, PAGE_W - 186)
    return math.max(h1, h2 or 0) + 3
end
function Draw.veil(self, c, y, b)
    local id = b[2]
    self:Link(c, "I can't stand it. Tell me anyway.", 0, y - 10, function() self.peeked[id] = true; self:Render() end)
    return 46
end
function Draw.links(self, c, y, b)
    local x, top = 0, y
    for _, id in ipairs(b[2]) do
        local label, where = nil, { id = id }
        for _, sec in ipairs(self.guide.db.faq) do if sec.id == id then label, where = sec.title, { faq = id } end end
        label = label or self.guide.db:Title(id, self.known)
        if x > PAGE_W - 190 then x, y = 0, y - 32 end
        local _, w = self:Link(c, label, x, y, function() self:Open(where) end)
        x = x + w + 28
    end
    return top - y + 34
end
function Draw.tracker(self, c, y)
    local level, done = Page.ParsePearl(self.guide.pearl)
    if level == nil then
        local str = self.guide.pearl == "none" and "She isn't in this part of the world. Ask again from the surface." or "Asking her..."
        local _, h = L.Text(c, CHATFONT, 24, str, 0, y - 4, PAGE_W, "FADED")
        return h + 12
    end
    local used = Draw.head(self, c, y, { "head", "Friendship "..level.." of 10" })
    for i, task in ipairs(Page.PEARL) do
        local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
        local x, ty = col * PAGE_W / 2, y - used - row * 30
        L.Pic(c, "images/global_redux.xml", done[task[1]] and "checkbox_normal_check.tex" or "checkbox_normal.tex", x + 13, ty - 13, 28)
        L.Text(c, CHATFONT, 23, task[2], x + 34, ty, PAGE_W / 2 - 42, done[task[1]] and "FADED" or "PLAIN")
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
    self.photobottom = nil
    for _, b in ipairs(blocks) do y = y - Draw[b[1]](self, content, y, b) end

    self.page = self.root:AddChild(self:Scroller(content, PAGE_W, PAGE_H, -y))
    self.page:SetPosition(PAGE_X, 14)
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
