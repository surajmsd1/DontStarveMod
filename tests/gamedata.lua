-- Loads names, recipes and stats from a copy of the game's own scripts, outside the game.
-- Set DST_SCRIPTS to that folder (the one holding strings.lua).
local root = (os.getenv("DST_SCRIPTS") or "/home/user/penguin0616/dst_gamescripts").."/"

local function Soft(name) -- a stand-in that swallows any indexing or call
    return setmetatable({}, { __index = function(t, k) local v = Soft(tostring(k)); rawset(t, k, v); return v end,
        __call = function() return Soft("call") end, __concat = function() return "" end,
        __add = function() return 1 end, __sub = function() return 1 end, __mul = function() return 1 end, __div = function() return 1 end, __unm = function() return 1 end })
end

local function RunSoft(file, env)
    env = setmetatable(env, { __index = function(_, k) local g = _G[k]; if g ~= nil then return g end return Soft(k) end })
    env.require = function() return Soft("module") end
    local f = assert(loadfile(root..file))
    setfenv(f, env)
    return f(), env
end

local G = {}
local _, senv = RunSoft("strings.lua", {})
G.STRINGS = senv.STRINGS
G.scrapbook = dofile(root.."screens/redux/scrapbookdata.lua")

G.recipes = {}
local function level(tech) return type(tech) == "table" and rawget(tech, "__lvl") and { X = tech.__lvl } or {} end
local TECH = setmetatable({}, { __index = function(_, k)
    local n = k == "NONE" and 0 or k:find("ONE") and 1 or k:find("TWO") and 2 or k:find("THREE") and 3 or 5
    if not (k == "NONE" or k:find("^SCIENCE") or k:find("^MAGIC")) then n = n + 5 end
    return { __lvl = n }
end })
local function Add(name, ingredients, tech, config)
    config = type(config) == "table" and config or {}
    local ing = {}
    for _, i in ipairs(ingredients) do if type(i.type) == "string" then ing[#ing + 1] = i end end
    G.recipes[config.product or name] = G.recipes[config.product or name] or { ingredients = ing, level = level(tech), builder_tag = rawget(config, "builder_tag"), builder_skill = rawget(config, "builder_skill") }
end
pcall(RunSoft, "recipes.lua", { AllRecipes = {}, TECH = TECH, Recipe2 = Add, NUM_HALLOWEEN_PUMPKINCARVERS = 0, NUM_TRINKETS = 0,
    Recipe = function(name, ing, _, tech, config) Add(name, ing, tech, config) end,
    Ingredient = function(t, n) return { type = t, amount = n } end, DeconstructRecipe = function() end })
G.daylen = 480
return G
