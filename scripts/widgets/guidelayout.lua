-- Small drawing helpers shared by the narrator's speech and his book.
-- Every picture is the game's own: nothing here is drawn by the mod.
local Widget = require "widgets/widget"
local Image = require "widgets/image"
local Text = require "widgets/text"
local UIAnim = require "widgets/uianim"

local L = {
    AVATARS = "images/avatars.xml", FACE = "avatar_waxwell.tex", -- Maxwell is "waxwell" inside the game
    SCRAPBOOK = "images/scrapbook.xml",
}
L.COLOURS = {
    INK = { .1, .07, .05, 1 },                                                     -- on paper
    PLAIN = { .93, .9, .84, 1 }, FADED = { .65, .62, .56, 1 }, GOLD = { .96, .84, .58, 1 }, -- on the dark panel, or straight over the world
    GOOD = { .74, .92, .56, 1 }, BAD = { 1, .56, .44, 1 }, LINK = { .98, .76, .36, 1 }, NEWS = { .8, .72, 1, 1 },
}

function L.Colour(name) return unpack(L.COLOURS[name]) end

-- Wrapped text whose TOP LEFT corner is at x, y (or top right, with fromright). Returns the widget, its height and its width.
function L.Text(parent, font, size, str, x, y, width, colour, fromright)
    local t = parent:AddChild(Text(font, size))
    t:SetHAlign(fromright and ANCHOR_RIGHT or ANCHOR_LEFT)
    t:SetColour(L.Colour(colour or "PLAIN"))
    t:SetMultilineTruncatedString(str, 40, width, nil, false)
    local w, h = t:GetRegionSize()
    t:SetPosition(x + (fromright and -w or w) / 2, y - h / 2)
    return t, h, w
end

function L.Pic(parent, atlas, tex, x, y, w, h)
    local i = parent:AddChild(Image(atlas, tex))
    i:SetSize(w, h or w)
    i:SetPosition(x, y)
    i:SetClickable(false)
    return i
end

-- The game's small icon of a prefab, if there is one. `dark` blacks it out.
function L.PrefabPic(parent, facts, prefabs, x, y, size, dark)
    for _, prefab in ipairs(prefabs) do
        local d = facts:Data(prefab)
        if d ~= nil and d.tex ~= nil then
            local atlas = GetScrapbookIconAtlas(d.tex) or GetInventoryItemAtlas(d.tex, true)
            if atlas ~= nil then
                local pic = L.Pic(parent, atlas, d.tex, x, y, size)
                if dark then pic:SetTint(0, 0, 0, .8) end
                return pic
            end
        end
    end
end

-- The living sprite, posed the way the game's Scrapbook poses it (screens/redux/scrapbookscreen.lua).
local function Sprite(parent, d, w, h, dark)
    local animal = parent:AddChild(UIAnim())
    animal:SetClickable(false)
    local a = animal:GetAnimState()
    a:SetBuild(d.build)
    a:SetBank(d.bank)
    a:SetPercent(d.anim or "", d.animpercent or .3)
    if d.facing ~= nil then
        animal:SetFacing(d.facing)
        a:MakeFacingDirty()
    end
    if d.overridebuild ~= nil then a:AddOverrideBuild(d.overridebuild) end
    a:Hide("snow")
    for _, layer in ipairs(d.hide or {}) do a:Hide(layer) end
    for _, symbol in ipairs(d.hidesymbol or {}) do a:HideSymbol(symbol) end
    local swaps = d.overridesymbol or {}
    if swaps[1] ~= nil and type(swaps[1]) ~= "table" then swaps = { swaps } end
    for _, s in ipairs(swaps) do
        a:OverrideSymbol(s[1], s[2], s[3])
        if s[4] ~= nil then a:SetSymbolMultColour(s[1], 1, 1, 1, tonumber(s[4])) end
    end
    if dark then
        a:SetMultColour(0, 0, 0, 1)
    elseif d.alpha ~= nil or d.multcolour ~= nil then
        local r, g, b = unpack(d.multcolour or { 1, 1, 1 })
        a:SetMultColour(r, g, b, d.alpha or 1)
    end
    local x1, y1, x2, y2 = a:GetVisualBB()
    local bw, bh = x2 - x1, y2 - y1
    if bw <= 0 or bh <= 0 then animal:Kill() return nil end
    local scale = math.min(w / bw, h / bh, .6)
    animal:SetScale(scale)
    animal:SetPosition(-(x1 + x2) / 2 * scale, (y1 + y2) / 2 * scale)
    return animal
end

local function Tape(parent, x, y, rotation, kind)
    local t = parent:AddChild(Image(L.SCRAPBOOK, kind))
    t:SetScale(.5)
    t:SetPosition(x, y)
    t:SetRotation(rotation)
    t:SetClickable(false)
end

-- A taped-in photograph, centred on x, y. what: { avatar= } or { prefabs= }. Returns nil when there is no picture.
function L.Photo(parent, facts, what, x, y, w, h, dark)
    local photo = parent:AddChild(Widget("photo"))
    local frame = photo:AddChild(Image("images/fepanel_fills.xml", "panel_fill_large.tex"))
    frame:ScaleToSize(w, h)
    if dark then frame:SetTint(.55, .5, .45, 1) end
    local drawn
    if what.avatar ~= nil then
        drawn = L.Pic(photo, L.AVATARS, "avatar_"..what.avatar..".tex", 0, 0, h * .72)
    else
        for _, prefab in ipairs(what.prefabs) do
            local d = facts:Data(prefab)
            if d ~= nil and d.build ~= nil and d.bank ~= nil then drawn = Sprite(photo, d, w - 36, h - 36, dark) end
            drawn = drawn or L.PrefabPic(photo, facts, { prefab }, 0, 0, h * .6, dark)
            if drawn ~= nil then break end
        end
    end
    if drawn == nil then photo:Kill() return nil end
    Tape(photo, 0, h / 2, 1.5, "tape1_centre.tex")
    photo:SetPosition(x, y)
    photo:SetRotation(1.5)
    photo:SetClickable(false)
    return photo
end

-- A torn note with handwriting on it; x, y is its top left corner. Returns its height.
function L.Note(parent, font, size, str, x, y, width)
    local note = parent:AddChild(Widget("note"))
    local paper = note:AddChild(Image(L.SCRAPBOOK, "scrap_wide.tex"))
    local t, h, w = L.Text(note, font, size, str, 0, 0, width - 48, "INK")
    t:SetPosition(0, 0)
    local pw, ph = w + 48, h + 34
    if pw / ph > 5 then paper:SetTexture(L.SCRAPBOOK, "scrap_thin.tex") end
    paper:ScaleToSize(pw, ph)
    Tape(note, -pw / 2 + 5, ph / 2 - 5, 45, "tape2_corner.tex")
    note:SetPosition(x + pw / 2, y - ph / 2)
    note:SetRotation(-1)
    note:SetClickable(false)
    return ph
end

return L
