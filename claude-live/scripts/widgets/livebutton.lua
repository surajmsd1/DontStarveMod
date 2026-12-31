-- "New version ready" at the top of the host's screen. One click and everyone gets it.
local Widget = require "widgets/widget"
local Text = require "widgets/text"
local ImageButton = require "widgets/imagebutton"

return Class(Widget, function(self, note, onclick)
    Widget._ctor(self, "LiveButton")
    self:SetVAnchor(ANCHOR_TOP)
    self:SetHAnchor(ANCHOR_MIDDLE)
    self:SetScaleMode(SCALEMODE_PROPORTIONAL)
    local root = self:AddChild(Widget("root"))
    root:SetPosition(0, -110)
    local b = root:AddChild(ImageButton("images/global_redux.xml", "button_carny_long_normal.tex", "button_carny_long_hover.tex", "button_carny_long_disabled.tex", "button_carny_long_down.tex"))
    b:SetFont(CHATFONT)
    b:SetTextSize(28)
    b:SetText("Load the new version")
    b:SetScale(.8)
    b:SetOnClick(function() onclick(); self:Kill() end)
    if note ~= nil and note ~= "" then
        local t = root:AddChild(Text(TALKINGFONT, 26))
        t:SetMultilineTruncatedString(note, 2, 520, nil, true)
        t:SetPosition(0, -48)
        t:SetClickable(false)
    end
end)
