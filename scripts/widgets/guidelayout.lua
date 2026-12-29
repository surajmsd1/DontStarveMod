-- Small drawing helpers shared by the pop-up card and the book.
local Image = require "widgets/image"
local Text = require "widgets/text"

local L = {
    UI = "images/guide_ui.xml",
    SKETCHES = "images/guide_sketches.xml",
    INK = { .13, .08, .05, 1 }, FADED = { .36, .24, .14, 1 }, GOOD = { .24, .33, .08, 1 }, BAD = { .52, .12, .07, 1 }, LINK = { .33, .15, .35, 1 },
}

function L.Colour(name) return unpack(L[name]) end

-- Wrapped text whose TOP LEFT corner is at x, y. Returns the widget and its height.
function L.Text(parent, font, size, str, x, y, width, colour)
    local t = parent:AddChild(Text(font, size))
    t:SetHAlign(ANCHOR_LEFT)
    t:SetColour(L.Colour(colour or "INK"))
    t:SetMultilineTruncatedString(str, 40, width, nil, false)
    local w, h = t:GetRegionSize()
    t:SetPosition(x + w / 2, y - h / 2)
    return t, h, w
end

function L.Pic(parent, atlas, tex, x, y, w, h)
    local i = parent:AddChild(Image(atlas, tex))
    i:SetSize(w, h or w)
    i:SetPosition(x, y)
    return i
end
function L.Icon(parent, name, x, y, size) return L.Pic(parent, L.UI, "icon_"..name..".tex", x, y, size) end

-- The game's own picture of a prefab, if there is one. Nil is normal: scenery often has none.
function L.PrefabPic(parent, facts, prefabs, x, y, size)
    for _, prefab in ipairs(prefabs) do
        local d = facts:Data(prefab)
        if d ~= nil and d.tex ~= nil then
            local atlas = GetScrapbookIconAtlas(d.tex) or GetInventoryItemAtlas(d.tex, true)
            if atlas ~= nil then return L.Pic(parent, atlas, d.tex, x, y, size) end
        end
    end
end

return L
