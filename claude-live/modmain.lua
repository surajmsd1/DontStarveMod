-- Claude Live: connects the live/ scripts to the running game.
-- The loader that swaps in updated files is in modworldgenmain.lua, which runs first.
local G = GLOBAL
local require = G.require
local NS = "ClaudeLive"
local config = {}
for _, name in ipairs({ "who_acts", "gm_days", "auto_update", "port" }) do config[name] = GetModConfigData(name) end

local json = require "json"
local Patch, Server, Client = require "live/patch", require "live/server", require "live/client"

-- Messages: server -> player, player -> server, shard -> shard
AddClientModRPCHandler(NS, "Tell", function(...) Client.Receive(...) end)
for name, fn in G.pairs({
    Hello = function(player, id) Server.OnHello(player, id) end,
    Have = function(player, id) Server.OnHave(player, id) end,
    Go = function(player) if player == G.ThePlayer or (G.TheNet:GetClientTableForUser(player.userid) or {}).admin then Server.Go() end end,
}) do
    AddModRPCHandler(NS, name, function(player, id) if type(id) == "string" then fn(player, id) end end)
end

local FromShard = {
    vote = function(userid, value) Server.CastVote(userid, value) end,
    say = function(text) Server.SayHere(text) end,
    order = function(str, host) Server.Order(json.decode(str), host) end,
    bored = function() Server.StartVote("Someone is bored. Shall I do something interesting?", Server.SomethingFun) end,
}
AddShardModRPCHandler(NS, "Shard", function(from, kind, ...)
    if G.tostring(from) ~= G.tostring(G.TheShard:GetShardId()) and FromShard[kind] ~= nil then FromShard[kind](...) end
end)

local link = {
    config = config, Bases = Patch.Bases,
    Tell = function(player, ...)
        if player == G.ThePlayer then Client.Receive(...)
        elseif player.userid ~= nil and player.userid ~= "" then SendModRPCToClient(CLIENT_MOD_RPC[NS]["Tell"], player.userid, ...) end
    end,
    TellShards = function(...) SendModRPCToShard(SHARD_MOD_RPC[NS]["Shard"], nil, ...) end,
    TellMaster = function(...) SendModRPCToShard(SHARD_MOD_RPC[NS]["Shard"], G.SHARDID.MASTER, ...) end,
    Query = function(path, body, fn) -- only ever this computer: the game refuses anything else
        G.TheSim:QueryServer("http://127.0.0.1:"..config.port..path, function(result, ok, code)
            fn(ok and code == 200 and result or nil)
        end, body ~= nil and "POST" or "GET", body)
    end,
}

AddSimPostInit(function()
    if G.TheWorld.ismastersim then Server.Start(link) end
end)

-- Chat: read it as it passes by, change nothing
local networking_say = G.Networking_Say
G.Networking_Say = function(guid, userid, name, prefab, message, colour, whisper, isemote, ...)
    networking_say(guid, userid, name, prefab, message, colour, whisper, isemote, ...)
    if message ~= nil and not isemote and G.TheWorld ~= nil and G.TheWorld.ismastersim then Server.OnChat(userid, message) end
end

AddPlayerPostInit(function(player)
    player:ListenForEvent("playeractivated", function(inst)
        if inst == G.ThePlayer then
            inst:DoTaskInTime(2, function() Client.Start(function(kind, id) SendModRPCToServer(MOD_RPC[NS][kind], id) end) end)
        end
    end)
end)
