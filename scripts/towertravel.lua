-- What a trip between lookout towers costs. The menu shows it and the server charges it, both from here.
-- A share of the traveller's maximum, so it weighs the same on everyone: 25 for Wilson (200), 9 for Wes (75).
local T = { SHARE = .125 }

function T.Cost(maxsanity) return math.floor(maxsanity * T.SHARE + .5) end

-- Server: takes the price. Returns false, and takes nothing, when they can't afford it.
function T.Pay(player)
    local sanity = player.components.sanity
    if sanity == nil then return true end
    local cost = T.Cost(sanity.max)
    if sanity.current < cost then return false end
    sanity:DoDelta(-cost)
    return true
end

return T
