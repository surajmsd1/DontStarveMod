-- The Master's speech bubble
-- Pops a portrait + speech bubble in the bottom-left corner of every
-- player's HUD when the server pushes a dialogue line. Stays for a
-- few seconds, then fades out. Pure HUD widget — no game pause, no
-- modal screen.
--
-- Spawn pattern in modmain.lua (server triggers, all clients render):
--   Server: SendModRPCToClient(...) with {speaker, text, duration}
--   Client RPC handler calls player._dnd_widget:Speak(speaker, text)
--
-- Lines wait their turn: a new one never cuts off the one being read.

local Widget = require "widgets/widget"
local Text = require "widgets/text"
local Image = require "widgets/image"

-- Maxwell is "waxwell" inside the game. Charlie has no portrait in the game files,
-- so she gets a dark square in her own colour, which suits her.
local PORTRAITS = {
    maxwell = {atlas = "images/avatars.xml", tex = "avatar_waxwell.tex"},
}

-- Speaker name colors (warm gold for Maxwell, cold purple for Charlie)
local SPEAKER_COLORS = {
    maxwell = {0.95, 0.85, 0.55, 1},
    charlie = {0.75, 0.55, 0.95, 1},
}

local DEFAULT_DURATION = 6  -- seconds the bubble stays before fading

local SurajsMaster = Class(Widget, function(self, owner)
    Widget._ctor(self, "SurajsMaster")
    self.owner = owner

    -- Anchor to bottom-left of the screen. SCALEMODE_PROPORTIONAL keeps
    -- the widget at a sane size across resolutions.
    self:SetVAnchor(ANCHOR_BOTTOM)
    self:SetHAnchor(ANCHOR_LEFT)
    self:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self:SetPosition(20, 150)  -- everything below is laid out rightwards from here

    -- Container for the whole popup so we can fade/tween it as one unit.
    self.root = self:AddChild(Widget("dnd_root"))
    self.root:Hide()

    -- Bubble background (dark parchment vibe with warm border)
    self.frame = self.root:AddChild(Image("images/global.xml", "square.tex"))
    self.frame:SetTint(0.25, 0.2, 0.15, 0.95)
    self.frame:SetSize(384, 100)
    self.frame:SetPosition(284, 0)

    self.bg = self.root:AddChild(Image("images/global.xml", "square.tex"))
    self.bg:SetTint(0.1, 0.08, 0.08, 0.95)
    self.bg:SetSize(380, 96)
    self.bg:SetPosition(284, 0)

    -- Portrait image (best-effort; falls back to colored square)
    self.portrait_bg = self.root:AddChild(Image("images/global.xml", "square.tex"))
    self.portrait_bg:SetTint(0.3, 0.25, 0.18, 1)
    self.portrait_bg:SetSize(78, 78)
    self.portrait_bg:SetPosition(42, 0)

    self.portrait = self.root:AddChild(Image("images/global.xml", "square.tex"))
    self.portrait:SetSize(72, 72)
    self.portrait:SetPosition(42, 0)

    -- Speaker name label (top of bubble)
    self.speaker_label = self.root:AddChild(Text(BUTTONFONT, 18))
    self.speaker_label:SetPosition(284, 32)
    self.speaker_label:SetRegionSize(360, 24)
    self.speaker_label:SetHAlign(ANCHOR_LEFT)
    self.speaker_label:SetString("")

    -- Body text. Typewritten in Speak() so it doesn't appear all at once.
    self.body = self.root:AddChild(Text(TALKINGFONT or BODYTEXTFONT, 22))
    self.body:SetPosition(284, -10)
    self.body:SetRegionSize(360, 70)
    self.body:EnableWordWrap(true)
    self.body:SetHAlign(ANCHOR_LEFT or 0)
    self.body:SetString("")
    self.body:SetColour(0.95, 0.92, 0.85, 1)

    -- Internal state
    self._queue = {}
    self._busy = false
    self._speak_task = nil
    self._fade_task = nil
    self._char_task = nil
end)

function SurajsMaster:SetPortrait(speaker)
    local p = PORTRAITS[speaker]
    if p then
        self.portrait:SetTexture(p.atlas, p.tex)
        self.portrait:SetTint(1, 1, 1, 1)
    else
        local c = SPEAKER_COLORS[speaker] or {0.6, 0.6, 0.6, 1}
        self.portrait:SetTexture("images/global.xml", "square.tex")
        self.portrait:SetTint(c[1] * 0.35, c[2] * 0.35, c[3] * 0.35, 1)
    end
    self.portrait:SetSize(72, 72)
end

-- Cancel any pending tasks so a new line doesn't fight an old one.
function SurajsMaster:CancelPending()
    if self._speak_task then self._speak_task:Cancel(); self._speak_task = nil end
    if self._fade_task then self._fade_task:Cancel(); self._fade_task = nil end
    if self._char_task then self._char_task:Cancel(); self._char_task = nil end
end

-- Show a line. Called on each client when the server broadcasts dialogue.
--   speaker: "maxwell" | "charlie"
--   text:    the string
--   duration: how long the bubble stays after typing finishes (sec)
function SurajsMaster:Speak(speaker, text, duration)
    if not text or text == "" then return end
    if self._busy then
        if #self._queue < 3 then table.insert(self._queue, {speaker, text, duration}) end
        return
    end
    self._busy = true
    duration = duration or DEFAULT_DURATION
    self.root:Show()

    -- Speaker label + portrait
    local color = SPEAKER_COLORS[speaker] or {0.9, 0.9, 0.9, 1}
    self.speaker_label:SetColour(color[1], color[2], color[3], color[4])
    self.speaker_label:SetString(speaker == "charlie" and "CHARLIE" or "THE MASTER")
    self:SetPortrait(speaker)

    -- Typewriter effect: reveal one character every ~30ms. Snappy
    -- enough to read at normal pace, slow enough to feel intentional.
    local full = text
    local idx = 0
    self.body:SetString("")

    local function typeOne()
        idx = idx + 1
        if idx > #full then
            self._char_task = nil
            -- Schedule fade-out after the bubble has settled.
            self._fade_task = self.inst:DoTaskInTime(duration, function()
                self.root:Hide()
                self._fade_task = nil
                self._busy = false
                local nxt = table.remove(self._queue, 1)
                if nxt then self:Speak(nxt[1], nxt[2], nxt[3]) end
            end)
            return
        end
        self.body:SetString(string.sub(full, 1, idx))
        self._char_task = self.inst:DoTaskInTime(0.03, typeOne)
    end
    typeOne()
end

-- Force-hide (e.g. on player death or world unload)
function SurajsMaster:Silence()
    self:CancelPending()
    self._queue = {}
    self._busy = false
    self.root:Hide()
end

return SurajsMaster
