-- Understanding chat lines. Pure text in, plain tables out, so it can be tested without the game.
local T = {}

local NAMES = { claude = true, maxwell = true }
local GREETINGS = { hey = true, hi = true, hello = true, ok = true, okay = true, yo = true, oi = true, dear = true, so = true }

-- "hey claude, what do I do?" -> "what do I do?"   Anything not addressed to him -> nil
function T.Question(message)
    local first, rest = string.match(message, "^%s*(%a+)[%s,:!%.%-]*(.*)$")
    if first == nil then return nil end
    if GREETINGS[string.lower(first)] then first, rest = string.match(rest, "^(%a+)[%s,:!%.%-]*(.*)$") end
    if first == nil or not NAMES[string.lower(first)] then return nil end
    return rest
end

local YES = { yes = true, y = true, yeah = true, yep = true, yea = true, sure = true, ["do it"] = true, ["1"] = true }
local NO = { no = true, n = true, nope = true, nah = true, pass = true, ["2"] = true }
function T.Vote(message)
    local m = string.lower(string.match(message, "^%s*(.-)[%s!%.]*$"))
    if YES[m] then return true elseif NO[m] then return false end
end

-- Plain requests that need no Claude: { ["do"] = "update" | "vote" | "revive" | "event", who = }
function T.Request(question)
    local q = string.lower(string.match(question, "^%s*(.-)[%s!%.%?]*$"))
    if q == "update" or q == "reload" then return { ["do"] = "update" } end
    if q == "vote" or string.find(q, "bored") ~= nil then return { ["do"] = "vote" } end
    local who = string.match(q, "^revive%s*(.*)$") or string.match(q, "^bring%s+(.-)%s+back$") or string.match(q, "^please revive%s*(.*)$")
    if who ~= nil then return { ["do"] = "revive", who = (who == "" or who == "me") and "asker" or who } end
    return nil
end

return T
