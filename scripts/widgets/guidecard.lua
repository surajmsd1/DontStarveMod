-- The narrator: Maxwell's face in the corner, and what he says next to it.
-- No box and no background, just outlined words over the world, a line or two at a time.
-- Only the face can be clicked (it opens his book); clicks go straight through the words.
local Widget = require "widgets/widget"
local ImageButton = require "widgets/imagebutton"
local L = require "widgets/guidelayout"

local FACE, REST = 88, .7                                   -- size while talking; how much of it while quiet
local EDGE, TOP, CRAFTING_X, STATUS_X = 54, -54, 590, -290  -- slides clear of the open crafting menu; on the right, stays left of the clock
local WIDTH, TITLE, LINE, SMALL = 580, 42, 37, 26
local MIN_BEAT = 2.5                                        -- seconds

local GuideCard = Class(Widget, function(self, onclick, side, hovertext, fonts)
    Widget._ctor(self, "GuideCard")
    self.right = side == "right"
    self.fonts = fonts or { title = TALKINGFONT, text = TALKINGFONT }
    self:SetVAnchor(ANCHOR_TOP)
    self:SetHAnchor(self.right and ANCHOR_RIGHT or ANCHOR_LEFT)
    self:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self.root = self:AddChild(Widget("root"))
    self.face = self.root:AddChild(ImageButton(L.AVATARS, L.FACE))
    self.face:ForceImageSize(FACE, FACE)
    self.face:SetOnClick(onclick)
    if hovertext ~= nil then self.face:SetHoverText(hovertext, { offset_y = -50 }) end
    self.face:SetScale(REST)
    self.height = 0
    self:Avoid(false)
end)

function GuideCard:Avoid(craftingopen)
    self.root:SetPosition(self.right and STATUS_X or craftingopen and CRAFTING_X or EDGE, TOP)
end

local function Words(str) local _, n = string.gsub(str, "%S+", "") return n end

-- beats: { { {style, text}, ... }, ... } from Page.Beats. Each gets MIN_BEAT, and the rest of `time` is shared by how long they take to read.
function GuideCard:Present(beats, time)
    self:Silence()
    local counts, total = {}, 0
    for i, beat in ipairs(beats) do
        counts[i] = 0
        for _, line in ipairs(beat) do counts[i] = counts[i] + Words(line[2]) end
        total = total + counts[i]
    end
    local at, least = 0, math.min(MIN_BEAT, time / #beats)
    self.tasks = {}
    for i, beat in ipairs(beats) do
        if i == 1 then self:Say(beat)
        else table.insert(self.tasks, self.inst:DoTaskInTime(at, function() self:Say(beat) end)) end
        at = at + least + (time - least * #beats) * counts[i] / total
    end
    self.face:ScaleTo(REST, 1, .2)
end

local STYLES = {
    title = { TITLE, "GOLD" }, say = { LINE, "PLAIN" }, good = { LINE, "GOOD" }, bad = { LINE, "BAD" }, tip = { LINE, "PLAIN" },
    news = { SMALL, "NEWS" }, key = { SMALL, "FADED" },
}

function GuideCard:Say(beat)
    if self.words ~= nil then self.words:Kill() end
    self.words = self.root:AddChild(Widget("words"))
    local x, y = (self.right and -1 or 1) * (FACE / 2 + 12), FACE / 2 - 4
    for _, line in ipairs(beat) do
        local style = STYLES[line[1]]
        local t, h = L.Text(self.words, line[1] == "title" and self.fonts.title or self.fonts.text, style[1], line[2], x, y, WIDTH, style[2], self.right)
        t:SetClickable(false)
        y = y - h - 3
    end
    self.words:SetClickable(false)
    self.height = FACE / 2 - y
end

function GuideCard:Silence()
    for _, task in ipairs(self.tasks or {}) do task:Cancel() end
    self.tasks = nil
    if self.words ~= nil then self.words:Kill() end
    self.words = nil
    self.height = 0
end

function GuideCard:Dismiss()
    if self.words == nil then return end
    self:Silence()
    self.face:ScaleTo(1, REST, .25)
end

return GuideCard
