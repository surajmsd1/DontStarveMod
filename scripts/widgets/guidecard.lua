-- The narrator's pop-up. Three looks: a remark (musing), a card, and the bigger "inspected" card.
-- Clicking it opens the full page.
local Widget = require "widgets/widget"
local ImageButton = require "widgets/imagebutton"
local L = require "widgets/guidelayout"

local WIDTH, PAD, TEXTX = 400, 24, 58
local TOP, LEFT, LEFT_CRAFTING = -14, 96, 640 -- slides clear of the open crafting menu

local GuideCard = Class(Widget, function(self, onclick, side)
    Widget._ctor(self, "GuideCard")
    self.onclick = onclick
    self.right = side == "right"
    self:SetVAnchor(ANCHOR_TOP)
    self:SetHAnchor(self.right and ANCHOR_RIGHT or ANCHOR_LEFT)
    self:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self.root = self:AddChild(Widget("root"))
    self:Hide()
end)

function GuideCard:RestX(craftingopen)
    if self.right then return -WIDTH - 230 end
    return craftingopen and LEFT_CRAFTING or LEFT
end

-- content: { musing= } or { title=, quip=, good=, bad=, tip=, lead=, prefabs=, inspect=, key= }
function GuideCard:Present(content, facts, craftingopen)
    if self.panel ~= nil then self.panel:Kill() end
    local p = self.root:AddChild(Widget("panel"))
    self.panel = p

    local texture = content.musing ~= nil and "bubble.tex" or "card.tex"
    local bg = p:AddChild(ImageButton(L.UI, texture, texture, texture, texture, texture))
    bg.scale_on_focus, bg.move_on_click = false, false
    bg:SetOnClick(function() self.onclick() end)

    local y, h = -PAD, 0
    local textwidth = WIDTH - TEXTX - PAD
    if content.musing ~= nil then
        _, h = L.Text(p, CHATFONT, 21, content.musing, TEXTX + 14, y, textwidth - 14)
        y = y - math.max(h, 34)
    else
        local quipwidth = WIDTH - TEXTX - PAD - 14
        if content.prefabs ~= nil and L.PrefabPic(p, facts, content.prefabs, WIDTH - PAD - 24, y - 24, 48) ~= nil then quipwidth = quipwidth - 48 end
        if content.lead ~= nil then
            _, h = L.Text(p, CHATFONT, 16, content.lead, TEXTX + 14, y, quipwidth, "LINK")
            y = y - h - 1
        end
        _, h = L.Text(p, HEADERFONT, 24, content.title, TEXTX + 14, y, quipwidth)
        y = y - h - 2
        _, h = L.Text(p, CHATFONT, 19, content.quip, TEXTX + 14, y, quipwidth, "FADED")
        y = math.min(y - h - 7, -PAD - 52)
        for _, row in ipairs({ { "good", content.good, "GOOD" }, { "bad", content.bad, "BAD" }, { "tip", content.inspect and content.tip or nil, "INK" } }) do
            if row[2] ~= nil then
                L.Icon(p, row[1], PAD + 14, y - 13, 26)
                _, h = L.Text(p, CHATFONT, 19, row[2], TEXTX, y, textwidth, row[3])
                y = y - math.max(h, 26) - 5
            end
        end
        if content.key ~= nil then
            _, h = L.Text(p, CHATFONT, 15, content.key, TEXTX, y, textwidth, "FADED")
            y = y - h
        end
    end
    L.Icon(p, "narrator", 34, -PAD - 14, 62)

    local height = -y + PAD - 6
    bg:ForceImageSize(WIDTH, height)
    bg:SetPosition(WIDTH / 2, -height / 2)
    bg:MoveToBack()
    self.height = height

    self:Show()
    local x = self:RestX(craftingopen)
    self.root:CancelMoveTo()
    self.root:SetPosition(x, TOP)
    self.root:MoveTo(Vector3(x, height + 20, 0), Vector3(x, TOP, 0), .3)
end

function GuideCard:Avoid(craftingopen)
    if self.shown and self.height ~= nil and not self.right and self.wasopen ~= craftingopen then
        self.root:CancelMoveTo()
        self.root:SetPosition(self:RestX(craftingopen), TOP)
    end
    self.wasopen = craftingopen
end

function GuideCard:Dismiss()
    if self.panel == nil then return end
    local x = self.root:GetPosition().x
    self.root:CancelMoveTo()
    self.root:MoveTo(Vector3(x, TOP, 0), Vector3(x, (self.height or 200) + 20, 0), .25, function()
        self:Hide()
    end)
end

return GuideCard
