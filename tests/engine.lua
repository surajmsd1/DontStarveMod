-- A stand-in for the game engine: enough to run the game's own widget code, the mod's modmain-side code
-- and a pretend world with one or more players. Not the real game, but the same Lua files.
-- Undeclared globals raise an error exactly as they do in the game (strict mode).
local E = { root = (os.getenv("DST_SCRIPTS") or "/home/user/penguin0616/dst_gamescripts").."/", time = 0, tasks = {}, updating = {}, sent = {} }
local widths = dofile("tests/fontwidths.lua")
package.path = "scripts/?.lua;"..E.root.."?.lua;tests/?.lua;"..package.path

local function Noop() end
local function Quiet(t) return setmetatable(t or {}, { __index = function() return Noop end }) end -- accepts any method call
E.Quiet = Quiet

-- The real files ---------------------------------------------------------------------------------
MODS_ENABLED = false; CONFIGURATION = "PRODUCTION"; PLATFORM = "LINUX_STEAM"; BRANCH = "release"
require "class"
function IsConsole() return false end
function IsSteamDeck() return false end
function IsRail() return false end
function IsNotConsole() return true end
require "vector3"
local data = require "gamedata"
STRINGS = data.STRINGS
AllRecipes = data.recipes
for name, v in pairs({ ANCHOR_MIDDLE = 0, ANCHOR_LEFT = 1, ANCHOR_RIGHT = 2, ANCHOR_TOP = 1, ANCHOR_BOTTOM = 2, SCALEMODE_NONE = 0, SCALEMODE_FILLSCREEN = 1,
    SCALEMODE_PROPORTIONAL = 2, KEY_G = 103, KEY_SPACE = 32, CONTROL_CANCEL = 30, CONTROL_MENU_BACK = 83, CONTROL_ACCEPT = 29, CONTROL_SCROLLBACK = 31, CONTROL_SCROLLFWD = 32,
    CONTROL_PRIMARY = 0, MOVE_UP = 1, MOVE_DOWN = 2, MOVE_LEFT = 3, MOVE_RIGHT = 4, RESOLUTION_X = 1280, RESOLUTION_Y = 720,
    BLENDMODE = {}, GRAVITY = 0, WRAP_MODE = {}, EQUIPSLOTS = { HANDS = "hands", HEAD = "head", BODY = "body" }, FE_MUSIC = "", WHITE = { 1, 1, 1, 1 }, BLACK = { 0, 0, 0, 1 },
    HOUNDWARNINGTYPE = { LVL1 = 0, LVL1_WORM = 4 }, BRANCHES = {}, DEFAULTFONT = "opensans", BUTTONFONT = "buttonfont", TITLEFONT = "bp100", BODYTEXTFONT = "stint", HEADERFONT = "hammerhead",
    CHATFONT = "bellefair", NEWFONT = "spirequal", NEWFONT_OUTLINE = "spirequal", UIFONT = "x", TALKINGFONT = "t", NUMBERFONT = "n", CHATFONT_OUTLINE = "bellefair", FRONTEND_TITLEFONT = "x",
    UICOLOURS = { BLACK = { 0, 0, 0, 1 }, GREY = { .5, .5, .5, 1 }, BROWN_DARK = { .31, .24, .15, 1 }, GOLD = { 1, 1, 0, 1 } }, TUNING = { TOTAL_DAY_TIME = 480 } }) do _G[name] = v end
function GetTime() return E.time end
GetStaticTime, GetTimeReal = GetTime, GetTime
function ClickMouseoverSoundReduction() end
LOC = { GetTextScale = function() return 1 end, GetShouldTextFit = function() return true end }
function resolvefilepath(p) return p end
function softresolvefilepath(p) return p end
function kleifileexists(p) local f = io.open(p) if f then f:close() end return f ~= nil end
DEFAULT_FALLBACK_TABLE_OUTLINE = {}
function printwrap() end
function FunctionOrValue(v, ...) if type(v) == "function" then return v(...) end return v end
function debugstack() return debug.traceback() end
function IsPaused() return false end
function math.clamp(n, lo, hi) return math.max(lo, math.min(hi, n)) end
function string.utf8sub(s, i, j) return s:sub(i, j) end -- engine function; our texts are plain ASCII
function string.utf8len(s) return #s end
function IsWhiteSpace(c) return c == 32 or c == 9 end
function IsNewLine(c) return c == 10 or c == 11 or c == 12 or c == 13 end
function GetScrapbookIconAtlas(tex) return E.pictures ~= nil and "images/scrapbook_icons1.xml" or nil end
function GetInventoryItemAtlas(tex, strict) return nil end

-- Entities -----------------------------------------------------------------------------------------
local Ent = {}
Ent.__index = Ent
function Ent:IsValid() return not self.removed end
function Ent:AddTag(t) self.tags[t] = true end
function Ent:RemoveTag(t) self.tags[t] = nil end
function Ent:HasTag(t) return self.tags[t] == true end
function Ent:AddComponent(name) self.components[name] = require("components/"..name)(self) end
function Ent:ListenForEvent(e, fn) self.events[e] = self.events[e] or {}; table.insert(self.events[e], fn) end
function Ent:PushEvent(e, d) for _, fn in ipairs(self.events[e] or {}) do fn(self, d) end end
function Ent:DoTaskInTime(t, fn, ...) table.insert(E.tasks, { at = E.time + t, fn = fn, inst = self, args = { ... } }) return Quiet() end
function Ent:DoPeriodicTask(t, fn, ...) table.insert(E.tasks, { at = E.time + t, every = t, fn = fn, inst = self, args = { ... } }) return Quiet() end
Ent.DoStaticTaskInTime, Ent.DoStaticPeriodicTask = Ent.DoTaskInTime, Ent.DoPeriodicTask
function Ent:StartWallUpdatingComponent(c) self.wall = c end
function Ent:StopWallUpdatingComponent() self.wall = nil end
Ent.StartUpdatingComponent, Ent.StopUpdatingComponent = Ent.StartWallUpdatingComponent, Ent.StopWallUpdatingComponent
function Ent:GetDistanceSqToInst(o) local dx, dz = self.x - o.x, self.z - o.z return dx * dx + dz * dz end
function Ent:Remove() self:PushEvent("onremove"); self.removed = true end

local function TextSize(w)
    local font = (w.font == "bellefair" and widths.body) or widths[w.font] or widths.head
    local widest, lines = 0, 0
    for line in (w.str.."\n"):gmatch("(.-)\n") do
        local n = 0
        for i = 1, #line do n = n + (font[line:byte(i) - 31] or .5) end
        widest, lines = math.max(widest, n), lines + 1
    end
    return widest * w.size * E.GLYPH, (w.str == "" and 0 or lines) * w.size
end
E.GLYPH = .92 -- letter size compared to line height

function CreateEntity()
    local inst = setmetatable({ tags = {}, components = {}, events = {}, x = 0, z = 0 }, Ent)
    local ui = { x = 0, y = 0, sx = 1, sy = 1, visible = true }
    inst.ui = ui
    local function M(t) return setmetatable(t, { __index = function(_, k) error("engine stub: no method "..tostring(k), 2) end }) end
    local transform = M({
        SetPosition = function(_, x, y) ui.x, ui.y = x, y or 0 end, GetLocalPosition = function() return ui.x, ui.y, 0 end,
        GetWorldPosition = function() return ui.x, ui.y, 0 end, SetScale = function(_, x, y) ui.sx, ui.sy = x, y or x end, GetScale = function() return ui.sx, ui.sy, 1 end,
        SetHAnchor = function(_, a) ui.ha = a end, SetVAnchor = function(_, a) ui.va = a end, SetScaleMode = Noop, SetMaxPropUpscale = Noop, SetFacing = Noop, SetRotation = Noop, GetRotation = function() return 0 end,
        SetScissor = function(_, x, y, w, h) ui.scissor = { x, y, w, h } end, UpdateTransform = Noop, GetWorldScale = function() return 1, 1, 1 end })
    inst.entity = M({
        SetName = Noop, CallPrefabConstructionComplete = Noop, IsValid = function() return not inst.removed end, SetClickable = Noop,
        SetParent = function() ui.order = E.Order() end, MoveToBack = function() ui.order = -E.Order() end, MoveToFront = function() ui.order = E.Order() end,
        Show = function() ui.visible = true end, Hide = function() ui.visible = false end, IsVisible = function() return ui.visible end,
        AddAnimState = function() ui.anim = {}; local an = ui.anim; inst.AnimState = M({ -- every sprite is a 200 x 260 box standing on its feet
            SetBuild = function(_, b) assert(type(b) == "string"); an.build = b end, SetBank = function(_, b) assert(type(b) == "string"); an.bank = b end,
            SetPercent = function(_, a, n) assert(type(a) == "string" and type(n) == "number"); an.anim = a end, MakeFacingDirty = Noop, AddOverrideBuild = Noop,
            Hide = Noop, HideSymbol = Noop, OverrideSymbol = Noop, SetSymbolMultColour = Noop, SetMultColour = function(_, r, g, b, a) an.colour = { r, g, b, a } end,
            GetVisualBB = function() return -100, -250, 100, 10 end }) end,
        AddUITransform = function() inst.UITransform = transform end,
        AddImageWidget = function() ui.image = { w = 64, h = 64 }; local im = ui.image; inst.ImageWidget = M({
            SetTexture = function(_, a, t) assert(type(a) == "string" and type(t) == "string", "bad texture"); im.atlas, im.tex = a, t; E.CheckTexture(a, t); if not im.sized then im.w, im.h = E.TexSize(a, t) end end,
            SetSize = function(_, w, h) if type(w) == "table" then w, h = w[1], w[2] end im.w, im.h, im.sized = w, h, true end, GetSize = function() return im.w, im.h end, SetTint = function(_, r, g, b, a) im.tint = { r, g, b, a } end,
            SetHAnchor = Noop, SetVAnchor = Noop, SetBlendMode = Noop, SetEffect = Noop, SetEffectParams = Noop, EnableEffectParams = Noop, SetUVScale = Noop, SetAlphaRange = Noop, SetUVMode = Noop, SetRadiusForRayTraces = Noop }) end,
        AddTextWidget = function() ui.text = { str = "", size = 20, font = "" }; local tx = ui.text; inst.TextWidget = M({
            SetFont = function(_, f) assert(type(f) == "string"); tx.font = f end, SetSize = function(_, s) tx.size = s end, SetColour = function(_, r, g, b, a) tx.colour = { r, g, b, a } end,
            SetString = function(_, s) tx.str = s or "" end, GetString = function() return tx.str end, SetHAnchor = function(_, a) tx.halign = a end, SetVAnchor = Noop, EnableWordWrap = Noop, EnableWhitespaceWrap = Noop,
            SetRegionSize = function(_, w, h) tx.rw, tx.rh = w, h end, ResetRegionSize = function() tx.rw = nil end, GetRegionSize = function() if tx.rw then return tx.rw, tx.rh end return TextSize(tx) end,
            SetHorizontalSqueeze = Noop, ShowEditCursor = Noop, SetEditCursorColour = Noop, HasOverflow = function() return tx.rw ~= nil and TextSize(tx) > tx.rw end }) end,
        AddTextEditWidget = function() local tx = ui.text; inst.TextEditWidget = M({ SetString = function(_, s) tx.str = s or "" end, GetString = function() return tx.str end, EnableScrollEditWindow = Noop,
            OnKeyDown = Noop, OnKeyUp = Noop, OnTextInput = function(_, c) tx.str = tx.str..c end, SetEditCursorPos = Noop, SetForceUpperCase = Noop, SetPassword = Noop }) end,
    })
    return inst
end
local order = 0
function E.Order() order = order + 1 return order end

-- the guide only uses the game's pictures, and only these names from the shared atlases (all seen in the game's scripts)
local KNOWN = {
    ["images/scrapbook.xml"] = "scrap_wide.tex scrap_thin.tex tape1_centre.tex tape2_corner.tex inv_item_background.tex",
    ["images/fepanel_fills.xml"] = "panel_fill_large.tex",
    ["images/avatars.xml"] = "avatar_wilson.tex avatar_willow.tex avatar_wendy.tex avatar_wolfgang.tex avatar_wx78.tex avatar_wickerbottom.tex avatar_woodie.tex avatar_wes.tex avatar_waxwell.tex "
        .."avatar_wathgrithr.tex avatar_webber.tex avatar_winona.tex avatar_warly.tex avatar_wormwood.tex avatar_wortox.tex avatar_wurt.tex avatar_walter.tex avatar_wanda.tex",
}
function E.CheckTexture(atlas, tex)
    if KNOWN[atlas] ~= nil then assert((" "..KNOWN[atlas].." "):find(" "..tex.." ", 1, true), "no "..tex.." in "..atlas) end
end
function E.TexSize(atlas, tex)
    if atlas:find("scrapbook.xml") or atlas:find("fepanel") then return 300, tex:find("tape") and 80 or 300 end
    if atlas:find("dialogrect") then return 60, 60 end
    return 64, 64
end

-- Singletons ----------------------------------------------------------------------------------------
TheFrontEnd = Quiet({ screens = {}, lastx = 0, lasty = 0 })
function TheFrontEnd:StartUpdatingWidget(w) E.updating[w] = true end
function TheFrontEnd:StopUpdatingWidget(w) E.updating[w] = nil end
function TheFrontEnd:GetSound() return Quiet() end
function TheFrontEnd:GetFadeLevel() return 0 end
function TheFrontEnd:PushScreen(s) table.insert(self.screens, s); if s.OnBecomeActive then s:OnBecomeActive() end end
function TheFrontEnd:PopScreen(s) for i, x in ipairs(self.screens) do if x == s then table.remove(self.screens, i) end end s:Kill() end
function TheFrontEnd:GetActiveScreen() return self.screens[#self.screens] end
TheInput = Quiet({ keys = {} })
function TheInput:ControllerAttached() return false end
function TheInput:GetControllerID() return 0 end
function TheInput:AddKeyDownHandler(k, fn) self.keys[k] = fn end
function TheInput:GetLocalizedControl() return "" end
function TheInput:GetScreenPosition() return Vector3(0, 0, 0) end
E.files = {}
TheSim = Quiet({})
function TheSim:GetScreenSize() return 1280, 720 end
function TheSim:SetPersistentString(name, str) E.files[name] = str end
function TheSim:GetPersistentString(name, fn) fn(E.files[name] ~= nil, E.files[name]) end
function TheSim:GetPosition() return 0, 0 end

-- every screen-sized frame
function E.Step(dt)
    E.time = E.time + dt
    local due = {}
    for i = #E.tasks, 1, -1 do local t = E.tasks[i]
        if t.inst.removed then table.remove(E.tasks, i)
        elseif t.at <= E.time then table.insert(due, 1, t); if t.every then t.at = t.at + t.every else table.remove(E.tasks, i) end end
    end
    table.sort(due, function(a, b) return a.at < b.at end)
    for _, t in ipairs(due) do if not t.inst.removed then t.fn(t.inst, unpack(t.args)) end end
    for w in pairs(E.updating) do if w.inst:IsValid() then w:OnUpdate(dt) else E.updating[w] = nil end end
    local s = TheFrontEnd:GetActiveScreen()
    if s ~= nil and s.OnUpdate ~= nil then s:OnUpdate(dt) end
end

-- What a player would see: a flat list of pictures and texts in 1280x720 space, back to front.
function E.Draw(widget)
    local out = {}
    local function Visit(w, x, y, sx, sy, clip)
        local ui = w.inst.ui
        if not ui.visible then return end
        if ui.ha ~= nil or ui.va ~= nil then
            x = ui.ha == ANCHOR_LEFT and 0 or ui.ha == ANCHOR_RIGHT and 1280 or 640
            y = ui.va == ANCHOR_TOP and 720 or ui.va == ANCHOR_BOTTOM and 0 or 360
        end
        x, y, sx, sy = x + ui.x * sx, y + ui.y * sy, sx * ui.sx, sy * ui.sy
        if ui.scissor ~= nil then clip = { x + ui.scissor[1] * sx, y + ui.scissor[2] * sy, ui.scissor[3] * sx, ui.scissor[4] * sy } end
        if ui.image ~= nil and ui.image.tex ~= nil then
            table.insert(out, { kind = "image", atlas = ui.image.atlas, tex = ui.image.tex, x = x, y = y, w = ui.image.w * sx, h = ui.image.h * sy, tint = ui.image.tint, clip = clip })
        end
        if ui.anim ~= nil then
            table.insert(out, { kind = "sprite", build = ui.anim.build, x = x, y = y + 120 * sy, w = 200 * sx, h = 260 * sy, colour = ui.anim.colour, clip = clip })
        end
        if ui.text ~= nil and ui.text.str ~= "" then
            local tw, th = TextSize(ui.text)
            table.insert(out, { kind = "text", str = ui.text.str, font = ui.text.font, size = ui.text.size * sy, x = x, y = y, w = tw * sx, h = th * sy, colour = ui.text.colour, halign = ui.text.halign, clip = clip })
        end
        local kids = {}
        for k in pairs(w.children) do table.insert(kids, k) end
        table.sort(kids, function(a, b) return (a.inst.ui.order or 0) < (b.inst.ui.order or 0) end)
        for _, k in ipairs(kids) do Visit(k, x, y, sx, sy, clip) end
    end
    Visit(widget, 0, 0, 1, 1, nil)
    return out
end

-- The world -----------------------------------------------------------------------------------------
E.things = {}
function E.Thing(prefab, x, z)
    local t = CreateEntity()
    t.prefab, t.x, t.z, t.anim = prefab, x or 0, z or 0, ""
    t.entity = Quiet({ IsVisible = function() return true end, FrustumCheck = function() return true end })
    t.AnimState = { IsCurrentAnimation = function(_, a) return t.anim == a end }
    t.Transform = { GetWorldPosition = function() return t.x, 0, t.z end }
    return t
end
function E.Put(prefab, x, z) local t = E.Thing(prefab, x, z); table.insert(E.things, t) return t end
function E.Clear() E.things = {} end
function TheSim:FindEntities(x, y, z, r, must, cant)
    local list = {}
    for _, t in ipairs(E.things) do
        local ok = (t.x - x) ^ 2 + (t.z - z) ^ 2 <= r * r and not t.removed
        for _, tag in ipairs(cant or {}) do if t:HasTag(tag) then ok = false end end
        if ok then table.insert(list, t) end
    end
    return list
end
function CanEntitySeeTarget(p, t) return not E.dark end
function CanEntitySeeInDark(p) return false end
RoadManager = { IsOnRoad = function() return E.road == true end }
WORLD_TILES = setmetatable({}, { __index = function(t, k) rawset(t, k, k) return k end })
AllPlayers = {}

local Widget
function E.NewPlayer(name, character)
    Widget = Widget or require "widgets/widget"
    local p = E.Thing(character or "wilson", 0, 0)
    p.name, p.userid = name, "KU_"..name
    p.stats = { hunger = 1, health = 1, sanity = 1, temp = 30, wet = 0 }
    p.items, p.equip = {}, {}
    p:AddTag("player")
    local function Pct(k) return { GetPercent = function() return p.stats[k] end } end
    p.replica = { hunger = Pct("hunger"), health = Pct("health"), sanity = { GetPercent = function() return p.stats.sanity end, IsLunacyMode = function() return p.lunar == true end },
        inventory = { GetItems = function() return p.items end, GetNumSlots = function() return 15 end, GetEquippedItem = function(_, s) return p.equip[s] end, GetOverflowContainer = function() return nil end } }
    p.LightWatcher = { IsInLight = function() return not E.dark end }
    function p:GetTemperature() return self.stats.temp end
    function p:GetMoisture() return self.stats.wet end
    function p:GetCurrentPlatform() return self.boat end
    function p:GetDisplayName() return self.name end
    p.HUD = Widget("HUD")
    p.HUD.IsCraftingOpen = function() return E.crafting == true end
    p.HUD.HasInputFocus = function() return TheFrontEnd:GetActiveScreen() ~= nil end
    table.insert(AllPlayers, p)
    return p
end

-- Loads a mod-side file the way modmain and modimport do: own environment, GLOBAL, the mod functions.
function E.ModEnv(config)
    local env = { GLOBAL = _G, playerpostinits = {} }
    for _, k in ipairs({ "pairs", "ipairs", "print", "math", "table", "type", "string", "tostring", "require", "Class", "TUNING" }) do env[k] = _G[k] end
    env.env = env
    env.GetModConfigData = function(name) return config[name] end
    env.Asset = function(kind, file) assert(io.open(file), "missing "..file); return { kind, file } end
    env.MODROOT, env.AddSimPostInit = "", function(fn) fn() end
    env.AddPlayerPostInit = function(fn) table.insert(env.playerpostinits, fn) end
    env.MOD_RPC, env.CLIENT_MOD_RPC, env.handlers = {}, {}, {}
    local function Register(where) return function(ns, name, fn)
        env[where][ns] = env[where][ns] or {}
        env[where][ns][name] = where..ns..name
        env.handlers[where..ns..name] = fn
    end end
    env.AddModRPCHandler, env.AddClientModRPCHandler = Register("MOD_RPC"), Register("CLIENT_MOD_RPC")
    env.SendModRPCToServer = function(id, ...) assert(id ~= nil, "unknown RPC"); table.insert(E.sent, { "server", id, ... }); env.handlers[id](ThePlayer, ...) end
    env.SendModRPCToClient = function(id, user, ...) assert(id ~= nil, "unknown RPC"); table.insert(E.sent, { user, id, ... }) end
    function env.Load(file) local f = assert(loadfile(file)); setfenv(f, env); f() end
    return env
end

function E.NewWorld()
    local w = CreateEntity()
    w.ismastersim = true
    w.state = { cycles = 0, phase = "day", time = 0, season = "autumn", remainingdaysinseason = 20, israining = false, isfullmoon = false }
    w.Map = { GetTileAtPoint = function() return E.tile end }
    w.net = { components = { shardstate = { GetMasterSessionId = function() return "TESTSESSION" end } } }
    TheWorld = w
    TheNet = Quiet({ IsDedicated = function() return false end, GetSessionIdentifier = function() return "X" end })
    ACTIONS = { LOOKAT = { fn = function() return true end } }
    return w
end

-- the parts of cooking and templates the guide uses
package.loaded["cooking"] = { ingredients = {} }
package.loaded["constants"] = true -- the names above stand in for it
package.loaded["widgets/wordpredictionwidget"] = function() return nil end

do -- the search box and the window, straight from the game's templates.lua (the rest of that file needs the full game)
    local f = assert(io.open(E.root.."widgets/redux/templates.lua")); local src = f:read("*a"); f:close()
    local fn = src:match("(function TEMPLATES%.StandardSingleLineTextEntry.-\nend)\n").."\n"..src:match("(function TEMPLATES%.RectangleWindow.-\nend)\n")
    package.loaded["widgets/redux/templates"] = assert(loadstring('local Widget, Image, TextEdit, NineSlice = require "widgets/widget", require "widgets/image", require "widgets/textedit", require "widgets/nineslice" local TEMPLATES = {} '..fn..' return TEMPLATES'))()
end

function E.Strict() -- from here on, reading a global nobody declared is an error, as in the game
    setmetatable(_G, { __index = function(_, k)
        if debug.getinfo(2, "S").what ~= "C" then error("variable '"..tostring(k).."' is not declared", 2) end
    end })
end
return E
