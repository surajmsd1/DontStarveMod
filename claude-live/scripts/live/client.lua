-- Each player's half: collects an update sent by the host's game, and shows the host's button.
local Patch = require "live/patch"
local C = {}

local incoming -- { id=, how=, size=, parts = {}, got = 0 }

local function Popup(title, text, buttons)
    local PopupDialogScreen = require "screens/redux/popupdialog"
    TheFrontEnd:PushScreen(PopupDialogScreen(title, text, buttons))
end

local function Unwrap(t)
    local str = table.concat(t.parts)
    if #str ~= t.size then return nil end
    if t.how == "zip" then
        local ok, out = pcall(function() return TheSim:DecodeAndUnzipString(str) end)
        return ok and out or nil
    end
    return str
end

local function Use(id)
    if incoming == nil or incoming.id ~= id or not incoming.ok then return false end
    Patch.Store(incoming.str, id)
    return true
end

C.kinds = {
    begin = function(id, how, size) incoming = { id = id, how = how, size = size, parts = {} } end,
    part = function(id, _, str) if incoming ~= nil and incoming.id == id then table.insert(incoming.parts, str) end end,
    ["end"] = function(id, rejoin)
        if incoming == nil or incoming.id ~= id then return end
        if incoming.how == "none" then incoming.ok = true
        else
            incoming.str = Unwrap(incoming)
            local pack, why = nil, "it arrived damaged"
            if incoming.str ~= nil then pack, why = Patch.Check(incoming.str) end
            incoming.ok = pack ~= nil and pack.id == id
            if not incoming.ok then print("[Claude Live] Can't use this update: "..tostring(why)) return end
        end
        C.Reply("Have", id)
        if rejoin and Use(id) then
            Popup("A newer version", "The host changed the mods while playing. Your game has the changes now. Leave and join again once to use them.", {
                { text = "Leave", cb = function() TheFrontEnd:PopScreen(); DoRestart(true) end },
                { text = "Later", cb = function() TheFrontEnd:PopScreen() end },
            })
        end
    end,
    use = function(id) if ThePlayer == nil or not TheWorld.ismastersim then Use(id) end end, -- the host's own game stores it itself
    ready = function(id, note)
        if ThePlayer == nil or ThePlayer.HUD == nil then return end
        if C.button ~= nil then C.button:Kill() end
        C.button = ThePlayer.HUD:AddChild(require("widgets/livebutton")(note, function()
            C.button = nil
            C.Reply("Go", id)
        end))
    end,
    line = function(text) ChatHistory:SendCommandResponse(text) end,
}

function C.Receive(kind, ...) if C.kinds[kind] ~= nil then C.kinds[kind](...) end end

function C.Start(reply)
    C.Reply = reply
    reply("Hello", Patch.Id())
    TheWorld:DoTaskInTime(20, Patch.Confirm)
end

return C
