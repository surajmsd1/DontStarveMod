-- The same thing in another shape: cooked, planted, taller, golden. Each opens the page on the left.
local V = {
  berrybush = { "berries_cooked" }, berrybush_juicy = { "berries_juicy_cooked" }, carrot = { "carrot_cooked", "carrot_seeds", "farm_plant_carrot" },
  seeds = { "seeds_cooked" }, cave_banana_tree = { "cave_banana_cooked" }, cactus = { "cactus_meat_cooked" },
  deciduoustree = { "acorn_cooked", "acorn_sapling", "deciduoustree_tall" },
  evergreen = { "evergreen_tall", "evergreen_sparse_tall", "pinecone_sapling", "lumpy_sapling" },
  eggs = { "bird_egg_cooked" }, smallbird = { "tallbirdegg_cooked", "tallbirdegg_cracked" },
  fish = { "eel_cooked" }, bullkelp_plant = { "kelp_cooked", "bullkelp_root" }, fig = { "fig_cooked", "oceantree_tall" },
  wobster = { "wobster_sheller_dead", "wobster_sheller_dead_cooked", "moonglass_wobster_den" },
  koalefant = { "trunk_summer", "trunk_winter", "trunk_cooked" }, mandrake = { "cookedmandrake" },
  farm = { "golden_farm_hoe" }, beebox = { "beebox_hermit" }, meatrack = { "meatrack_hermit" }, sapling = { "dug_sapling_moon" },
  cavespiders = { "spiderhole_rock" }, spiderkin = { "moonspiderden" }, spoiled_food = { "spoiled_fish", "spoiled_fish_small" },
  flower = { "flower_withered" }, moonbutterfly = { "moonbutterfly_sapling" }, rock_avocado_bush = { "rock_avocado_fruit_sprout", "rock_avocado_fruit_sprout_sapling" },
  flower_cave = { "lightflier" }, archive = { "archive_centipede_husk", "archive_lockbox", "archive_lockbox_dispencer", "archive_portal", "archive_rune_statue", "archive_security_desk", "archive_switch_base", "dustmoth", "dustmothden" },
  atrium = { "atrium_light", "atrium_overgrowth", "atrium_rubble" }, shark = {}, beequeenhive = { "beeguard" }, eyeofterror = { "eyeofterror_mini" },
  portal = { "multiplayer_portal_moonrock_constr_plans" }, turf = { "goldenpitchfork" }, cropveg = {}, farmseeds = { "farm_plant_randomseed" },
}
for _, veg in ipairs({ "asparagus", "corn", "dragonfruit", "durian", "eggplant", "garlic", "onion", "pepper", "pomegranate", "potato", "pumpkin", "tomato", "watermelon" }) do
  table.insert(V.cropveg, veg.."_cooked")
  table.insert(V.farmseeds, veg.."_seeds")
  table.insert(V.farmseeds, "farm_plant_"..veg)
end
for _, t in ipairs({ "archive", "beard_rug", "carpetfloor2", "cave", "cotl_brick", "cotl_gold", "desertdirt", "dragonfly", "fungus", "fungus_green", "fungus_moon", "fungus_red", "meteor", "monkey_ground", "mosaic_blue",
  "mosaic_grey", "mosaic_red", "mud", "pebblebeach", "ruinsbrick", "ruinsbrick_glow", "ruinstiles", "ruinstiles_glow", "ruinstrim", "ruinstrim_glow", "shellbeach", "sinkhole", "underrock" }) do table.insert(V.turf, "turf_"..t) end
return V
