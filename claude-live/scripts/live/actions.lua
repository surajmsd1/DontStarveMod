-- Everything Claude can make happen, as data. Runs on the server (game environment).
--   where = "player": done on whichever shard that player is on. who = a name, "asker", "everyone", "ghosts" or "host"
--   where = "world":  done once, on the main shard
--   private = true:   only for the host's own orders (this chat, or the helper's window), never for requests typed in the game
-- Orders are plain tables: { ["do"] = "give", who = "Wes", prefab = "log", count = 3 }
local A = { MAX_GIVE = 5, MAX_SPAWN = 4 }

-- What a request typed in the game may call up. The host's own orders can use any prefab.
local CREATURES = {}
for name in string.gmatch([[butterfly rabbit robin crow canary spider spider_warrior hound firehound icehound frog mosquito bee killerbee pigman bunnyman
    beefalo babybeefalo koalefant_summer koalefant_winter lightninggoat catcoon perd penguin merm monkey bat mole grassgekko squid knight bishop
    ghost krampus tallbird smallbird campfire flower berrybush evergreen marbletree]], "%S+") do CREATURES[name] = true end

local function Number(v, default, lo, hi) return math.max(lo, math.min(hi, math.floor(tonumber(v) or default))) end

local function Near(player, radius)
    local pos = player:GetPosition()
    local offset = FindWalkableOffset(pos, math.random() * 2 * PI, radius, 12, true)
    return offset ~= nil and pos + offset or pos
end

local function SetPercent(component, name)
    return { where = "player", help = name.." to a percentage: percent (0-100)", fn = function(p, o)
        if p:HasTag("playerghost") then return false, "is a ghost" end
        p.components[component]:SetPercent(Number(o.percent, 100, 1, 100) / 100)
        return true
    end }
end

local PRICES = { -- his mind, his lunch, a little blood, company
    function(p) p.components.sanity:DoDelta(-60) end,
    function(p) p.components.hunger:SetPercent(.15) end,
    function(p) if p.components.health.currenthealth > 50 then p.components.health:DoDelta(-40, false, "price") else p.components.sanity:DoDelta(-60) end end,
    function(p)
        for _ = 1, 3 do
            local s = SpawnPrefab("spider")
            s.Transform:SetPosition(Near(p, 10):Get())
            s.components.combat:SuggestTarget(p)
        end
    end,
}

A.list = {
    revive = { where = "player", help = "bring a ghost back to life", fn = function(p)
        if not p:HasTag("playerghost") then return false, "isn't dead" end
        p:PushEvent("respawnfromghost")
        return true
    end },
    heal = SetPercent("health", "health"), feed = SetPercent("hunger", "hunger"), calm = SetPercent("sanity", "sanity"),
    price = { where = "player", help = "take a random mysterious price from the player who asked", fn = function(p)
        if p:HasTag("playerghost") then return false, "has nothing left to take" end
        PRICES[math.random(#PRICES)](p)
        return true
    end },
    give = { where = "player", help = "put items in their pockets: prefab, count", fn = function(p, o, host)
        local count = Number(o.count, 1, 1, host and 40 or A.MAX_GIVE)
        for _ = 1, count do
            local item = PrefabExists(o.prefab) and SpawnPrefab(o.prefab) or nil
            if item == nil then return false, "no such thing as "..tostring(o.prefab) end
            if item.components.inventoryitem == nil or (not host and item:HasTag("irreplaceable")) then
                item:Remove()
                return false, tostring(o.prefab).." can't be handed out"
            end
            p.components.inventory:GiveItem(item, nil, p:GetPosition())
        end
        return true
    end },
    spawn = { where = "player", help = "make creatures or things appear near them: prefab, count", fn = function(p, o, host)
        if not PrefabExists(o.prefab) then return false, "no such thing as "..tostring(o.prefab) end
        if not host and not CREATURES[o.prefab] then return false, tostring(o.prefab).." is not on the menu" end
        for _ = 1, Number(o.count, 1, 1, host and 40 or A.MAX_SPAWN) do
            local thing = SpawnPrefab(o.prefab)
            if thing ~= nil then thing.Transform:SetPosition(Near(p, tonumber(o.distance) or 8):Get()) end
        end
        return true
    end },
    event = { where = "player", help = "start one of the Challenge events near them: id", fn = function(p, o)
        local challenge = rawget(_G, "SurajsChallenge")
        if challenge == nil then return false, "Suraj's Challenge isn't switched on" end
        if challenge.events[o.id] == nil then return false, "no event called "..tostring(o.id) end
        return challenge:TriggerEvent(o.id, p) ~= false
    end },
    teleport = { where = "player", help = "move them next to another player: to (a name)", fn = function(p, o, host, find)
        local to = find(o.to)
        if to == nil then return false, "can't find "..tostring(o.to) end
        p.Physics:Teleport(Near(to, 2):Get())
        return true
    end },
    lightning = { where = "player", help = "a lightning bolt close to them, for effect", fn = function(p)
        TheWorld:PushEvent("ms_sendlightningstrike", Near(p, 6))
        return true
    end },
    rain = { where = "world", help = "start or stop rain or snow: on (true/false)", fn = function(_, o)
        TheWorld:PushEvent("ms_forceprecipitation", o.on ~= false)
        return true
    end },
    nextphase = { where = "world", help = "skip to the next part of the day", private = true, fn = function() TheWorld:PushEvent("ms_nextphase") return true end },
    season = { where = "world", help = "change the season: season", private = true, fn = function(_, o) TheWorld:PushEvent("ms_setseason", o.season) return true end },
    announce = { where = "world", help = "a line at the top of everyone's screen: text", private = true, fn = function(_, o) TheNet:Announce(tostring(o.text)) return true end },
    lua = { where = "world", help = "any Lua: code", private = true, fn = function(_, o)
        local fn, err = loadstring(o.code, "order")
        if fn == nil then return false, err end
        local ok, out = pcall(fn)
        return ok, out ~= nil and tostring(out) or nil
    end },
    -- handled by server.lua: say {text, who}, vote {question, yes = {orders}}
}

local GROUPS = { -- lets an order travel through the public repository without anyone's name in it
    everyone = function() return true end,
    ghosts = function(p) return p:HasTag("playerghost") end,
    host = function(p) return p == ThePlayer or (TheNet:GetClientTableForUser(p.userid) or {}).admin == true end,
}

-- find(name) -> player on this shard, or nil. Returns nil when the order is for another shard, else true/false and a reason.
function A.Run(order, host, asker, find)
    local a = A.list[order["do"]]
    if a == nil then return false, "I don't know how to "..tostring(order["do"]) end
    if a.private and not host then return false, order["do"].." is for the host" end
    local targets = {}
    if a.where == "world" then
        if not TheWorld.ismastershard then return nil end
        targets = { false }
    elseif GROUPS[order.who] ~= nil then
        for _, p in ipairs(AllPlayers) do if GROUPS[order.who](p) then table.insert(targets, p) end end
        if #targets == 0 then return nil end
    else
        -- prices are only ever paid by the one who asked, and nobody gets moved by someone else's wish
        local mine = not host and (order["do"] == "price" or order["do"] == "teleport")
        local p = (mine or order.who == nil or order.who == "asker") and asker or not mine and find(order.who) or nil
        if p == nil then return nil end
        targets = { p }
    end
    for _, p in ipairs(targets) do
        local ok, done, why = pcall(a.fn, p or nil, order, host, find)
        if not ok then return false, tostring(done) end
        if not done then return false, (p and p:GetDisplayName().." " or "")..tostring(why or "nothing happened") end
        if a.where == "world" then return true, why end
    end
    return true
end

return A
