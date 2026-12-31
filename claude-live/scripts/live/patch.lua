-- Keeps a newer copy of the mods' Lua files and slips it under the game's loader at start-up.
-- The mods on disk are never touched, so taking an update back is simply not using it.
--
-- A pack is JSON: { id=, base={ modkey=version }, files={ { mod=, path=, src= } } }
-- Only files that differ from the released mods are in it, and it only fits the version it was made for.
local json = require "json"
local P = { BASE = "base", active = nil }

local STATE, PACK, PREVIOUS = "claude_live_state", "claude_live_pack", "claude_live_pack_previous"
local TRIES = 2 -- start-ups that may fail before an update is thrown away

local function Read(name)
    local out
    TheSim:GetPersistentString(name, function(ok, str) if ok and str ~= nil and str ~= "" then out = str end end)
    return out
end
local function Write(name, str) TheSim:SetPersistentString(name, str, false) end

local function Decode(str)
    if str == nil then return nil end
    local ok, t = pcall(json.decode, str)
    return ok and type(t) == "table" and t or nil
end

local function State() return Decode(Read(STATE)) or {} end
local function SaveState(s) Write(STATE, json.encode(s)) end

-- { [live_id] = { version=, folder= } } for every mod here that can be updated
function P.Bases()
    local out = {}
    for _, name in ipairs(KnownModIndex:GetModNames()) do
        local info = KnownModIndex:GetModInfo(name)
        if info ~= nil and info.live_id ~= nil and KnownModIndex:IsModEnabledAny(name) then out[info.live_id] = { version = info.version, folder = name } end
    end
    return out
end

-- Returns the decoded pack, or nil and the reason it can't be used here.
function P.Check(str)
    local pack = Decode(str)
    if pack == nil or type(pack.id) ~= "string" or type(pack.files) ~= "table" then return nil, "it arrived damaged" end
    local bases = P.Bases()
    for key, version in pairs(pack.base or {}) do
        local mine = bases[key] ~= nil and bases[key].version or nil
        if mine ~= version then return nil, "it was made for "..key.." "..tostring(version)..", but this game has "..tostring(mine) end
    end
    for _, f in ipairs(pack.files) do
        local fn, err = loadstring(f.src, "@"..f.mod.."/"..f.path)
        if fn == nil then return nil, "mistake in "..tostring(err) end
    end
    return pack
end

function P.Id() return P.active ~= nil and P.active.id or P.BASE end
function P.IsBad(id) return (State().bad or {})[id] == true end
function P.Pack() return P.active ~= nil and Read(PACK) or nil end

-- Use this pack from the next start-up on. nil goes back to the mods as installed.
function P.Store(str, id)
    local s = State()
    if str == nil then
        s.current = nil
    else
        if s.current ~= nil and s.current.good then Write(PREVIOUS, Read(PACK) or ""); s.previous = s.current end
        Write(PACK, str)
        s.current = { id = id, tries = 0 }
    end
    SaveState(s)
end

-- The world has been running for a while: this version is fine.
function P.Confirm()
    if P.active == nil then return end
    local s = State()
    if s.current ~= nil and s.current.id == P.active.id and not s.current.good then
        s.current.good = true
        SaveState(s)
    end
end

function P.Reject(why)
    print("[Claude Live] Update dropped: "..tostring(why))
    local s = State()
    if s.current ~= nil then
        s.bad = s.bad or {}
        s.bad[s.current.id] = true
        s.current = s.previous
        s.previous = nil
        if s.current ~= nil then Write(PACK, Read(PREVIOUS) or "") end
        SaveState(s)
    end
end

local function Pick() -- the pack to use this time, dropping those that failed before
    for _ = 1, 2 do
        local s = State()
        if s.current == nil then return nil end
        if not s.current.good and (s.current.tries or 0) >= TRIES then
            P.Reject("the game didn't survive "..s.current.id)
        else
            local pack, why = P.Check(Read(PACK))
            if pack ~= nil then
                if not s.current.good then s.current.tries = (s.current.tries or 0) + 1; SaveState(s) end
                return pack
            end
            P.Reject(why)
        end
    end
end

function P.Boot()
    P.active = Pick()
    if P.active == nil then return end
    local files, touched, bases = {}, {}, P.Bases()
    for _, f in ipairs(P.active.files) do
        local base = bases[f.mod]
        if base ~= nil then
            files[MODS_ROOT..base.folder.."/"..f.path] = f.src
            touched[base.folder] = true
        end
    end
    print("[Claude Live] Using update "..P.active.id.." ("..#P.active.files.." files)")
    local load = kleiloadlua
    kleiloadlua = function(filename, ...)
        local src = files[filename]
        if src ~= nil then
            local fn, err = loadstring(src, "@"..filename)
            return fn or err
        end
        return load(filename, ...)
    end
    -- A mod that fails to load would be switched off, and its buildings would vanish from the save.
    -- Stop the server before that can happen; the next start uses the version before this one.
    local init = ModManager.InitializeModMain
    ModManager.InitializeModMain = function(self, modname, ...)
        local ok = init(self, modname, ...)
        if ok == false and touched[modname] then
            P.Reject(modname.." failed to load with it")
            if TheNet:GetIsServer() then print("[Claude Live] Stopping to protect the save. Host again to get the previous version."); Shutdown() end
        end
        return ok
    end
end

return P
