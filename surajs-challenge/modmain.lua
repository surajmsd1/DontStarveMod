-- Suraj's Challenge: boxes, events, boss ambushes and the D&D master.
-- Event logic lives in scripts/surajs/, so this file only wires it to the game.

local MOD = "SurajsChallenge"

PrefabFiles = { "mysterybox", "cursedbox", "goldenbox" }

Assets = {
    Asset("ATLAS", "images/avatars.xml"),
    Asset("IMAGE", "images/avatars.tex"),
}

local NAMES = GLOBAL.STRINGS.NAMES
local DESCRIBE = GLOBAL.STRINGS.CHARACTERS.GENERIC.DESCRIBE
NAMES.MYSTERYBOX = "Mystery Box"
NAMES.CURSEDBOX = "Cursed Box"
NAMES.GOLDENBOX = "Golden Box"
DESCRIBE.MYSTERYBOX = "I wonder what's inside..."
DESCRIBE.CURSEDBOX = "It radiates dark energy..."
DESCRIBE.GOLDENBOX = "It shimmers with good fortune!"

local Dialogue = require "surajs/dialogue"
local Director = require "surajs/director"

local DAILY = GetModConfigData("daily_events") ~= false
local MASTER = GetModConfigData("master") ~= false

-- ---------------------------------------------------------------------------
-- The Master: the server picks a line, clients draw it
-- ---------------------------------------------------------------------------

local function ShowLine(speaker, text)
    local player = GLOBAL.ThePlayer
    if player and player._surajs_master then
        player._surajs_master:Speak(speaker, text)
    end
end

AddClientModRPCHandler(MOD, "Speak", ShowLine)

-- to_player nil means everyone.
local function Speak(category, to_player)
    if not MASTER or not GLOBAL.TheWorld or not GLOBAL.TheWorld.ismastersim then return end
    local line = Dialogue.Pick(category)
    if not line then return end
    SendModRPCToClient(CLIENT_MOD_RPC[MOD]["Speak"], to_player and to_player.userid or nil, line.speaker, line.text)
end

AddPlayerPostInit(function(player)
    -- Client: the bubble
    player:DoTaskInTime(1, function()
        if player ~= GLOBAL.ThePlayer or not player.HUD or player._surajs_master then return end
        local Master = require "widgets/surajs_master"
        player._surajs_master = player.HUD.root:AddChild(Master(player))
    end)

    -- Server: greet only the person who joined, and mock only real deaths
    if GLOBAL.TheWorld and GLOBAL.TheWorld.ismastersim then
        player:DoTaskInTime(6, function()
            if player:IsValid() then Speak("intro", player) end
        end)
        player:ListenForEvent("death", function() Speak("player_died") end)
    end
end)

-- ---------------------------------------------------------------------------
-- Events
-- ---------------------------------------------------------------------------

AddPrefabPostInit("world", function(world)
    if not world.ismastersim or world:HasTag("cave") then return end

    world:DoTaskInTime(0, function()
        local director = Director.Create(world, Speak)
        world.surajs_director = director
        -- Boxes and the console reach it through this global
        GLOBAL.rawset(GLOBAL, "SurajsChallenge", director)

        world:WatchWorldState("phase", function(_, phase)
            if phase ~= "day" then return end
            local day = world.state.cycles
            if day > 0 and day % 10 == 0 then Speak("day_milestone") end
            if DAILY then director:OnDayStart() end
        end)
        world:WatchWorldState("season", function(_, season)
            if DAILY then director:OnSeasonChange(season) end
        end)
    end)
end)
