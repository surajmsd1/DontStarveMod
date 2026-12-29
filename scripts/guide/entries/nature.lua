-- Plants, rocks, trees and the raw materials they give.
-- Fields are explained in scripts/guide/README.md
return function(E)

E "butterfly" { cat = "creature", see = {"butterfly", "butterflywings"},
  quip = "Aw. So delicate. So full of protein.",
  good = "Early healing. Each one drops wings worth 8 health.",
  bad  = "Killing them counts as naughty. Do it a lot and somebody keeps a list.",
  tip  = "Walk right up, hold Ctrl and press F. One hit does it. Eat the wings raw when hurt, or save them for a Butter Muffin.",
  more = {
    {"Best use", "Butter Muffin: 1 set of wings, 1 vegetable and 2 filler (berries work). That gives 20 health and 37.5 hunger, and it keeps for 15 days."},
    {"The jackpot", "Rarely one drops Butter instead. Do not eat it plain. Butter, berries and an egg make Waffles, worth 60 health."},
    {"Catch, don't kill", "A bug net takes them alive. Plant a live butterfly on the ground and it becomes a flower, which is how you grow a bee farm wherever you like."},
  }, see_also = {"flower", "beebox", "crockpot"} }

E "flower" { see = {"flower", "petals", "flower_rose"},
  quip = "Stop and smell the flowers. Then rip them out of the ground.",
  good = "Picking one gives +5 sanity. Butterflies come from flowers, and bees make honey from them.",
  bad  = "Every flower you pick is one fewer butterfly tomorrow. Strip a meadow and it stays stripped.",
  tip  = "12 petals make a Garland, a hat that slowly restores sanity and needs no science. Make one on day one.",
  more = {
    {"Leave some", "Flowers near your base are worth more alive. They spawn butterflies all day, and a Bee Box needs them close by."},
    {"Grow more", "Catch butterflies in a bug net and plant them. It costs nothing but patience."},
    {"Roses bite", "The odd rose pricks you for 1 damage. Beauty has standards."},
  }, see_also = {"flowerhat", "butterfly", "sanity"} }

E "flower_evil" { see = {"flower_evil", "petals_evil"},
  quip = "I planted those. You're welcome.",
  good = "4 dark petals become Nightmare Fuel once you have magic, and fuel is in nearly every magic recipe.",
  bad  = "Just standing near them drains your sanity, and picking them drains more.",
  tip  = "Before you have magic, walk around them. After that, pick them with a Garland on.",
  see_also = {"nightmarefuel", "sanity"} }

E "grass" { see = {"grass", "cutgrass"},
  quip = "Grass. The secret ingredient in everything, except lawns.",
  good = "Rope, torches, campfires, traps, backpacks: half of survival is grass.",
  bad  = "It burns beautifully. One stray torch and your whole supply is a bonfire.",
  tip  = "Take every tuft you pass on day one. You want 10 for a torch and some rope, then keep going to 40.",
  more = {
    {"Move it home", "Dig tufts up with a shovel and replant them at base. A transplanted tuft gives nothing until you feed it manure or another fertilizer."},
    {"It gets tired", "Transplanted grass stops growing after a number of pickings. More fertilizer wakes it up."},
    {"Seasons", "Grass does not regrow in winter. Fill a chest before the snow."},
  }, see_also = {"sapling", "torch", "poop"} }

E "sapling" { see = {"sapling", "twigs", "sapling_moon"},
  quip = "Twigs! Sharp little sticks for a soft little person.",
  good = "Every tool, torch and spear starts with twigs. In a crock pot, one twig makes safe filler for kabobs and fish sticks.",
  bad  = "They stop growing in winter, and too many twigs in a pot make inedible goop.",
  tip  = "Collect 20 on your first morning. Later, dig saplings up with a shovel. Replanted saplings do not need fertilizer to start growing.",
  see_also = {"grass", "axe", "crockpot"} }

E "flint" { quip = "A sharp rock. Finally, someone on your level.",
  good = "The start of all tools: axe and pickaxe need just one each, plus a twig.",
  bad  = "Nothing on day one, everything by day three. Run out and you're punching trees. You cannot punch trees.",
  tip  = "Loose flint lies about in rocky ground and along most paths. Grab it first: 1 twig + 1 flint is an axe.",
  see_also = {"axe", "pickaxe", "rock1"} }

E "rock1" { name = "Boulder", see = {"rock1", "rock2", "rock_flintless", "rock_flintless_med", "rock_flintless_low", "rock_moon"},
  quip = "It's a rock. Do try not to lose to it.",
  good = "Stone, flint, nitre and, in the ones with yellow veins, gold.",
  bad  = "Each takes a chunk of a pickaxe that only has 33 swings. Mine the gold-veined ones first.",
  tip  = "You need 1 gold for a Science Machine and more for the Alchemy Engine. Look for gold flecks before swinging.",
  see_also = {"goldnugget", "nitre", "pickaxe"} }

E "rocks" { quip = "Pocket rocks! How far you've come.",
  good = "12 rocks and 2 logs make a Fire Pit that never disappears. 3 become a cut stone for crock pots and iceboxes.",
  bad  = "Heavy on slots, light on excitement. Don't carry 80 of them to a hound fight.",
  tip  = "Aim for about 30: fire pit, Science Machine, crock pot.", see_also = {"firepit", "researchlab", "crockpot"} }

E "goldnugget" { quip = "Shiny. Useless to eat. Worth killing for. My favourite.",
  good = "Unlocks science: 1 for the Science Machine, 2 for an Icebox, 6 for a Birdcage.",
  bad  = "There is never as much as you think, and Luxury tools eat it quickly.",
  tip  = "No gold? The Pig King trades it for meat and for the silly trinkets you dig from graves.",
  see_also = {"pigking", "researchlab", "rock1"} }

E "nitre" { quip = "Do not lick it. Do put it next to fire. No, wait. Other way round.",
  good = "For gunpowder, electrical doodads and Endothermic Fires, the cold flames that save you in summer.",
  bad  = "Of no use at all in your first week. It will still fill your pockets.",
  tip  = "Keep about 10 in a chest and leave the rest.", see_also = {"gunpowder", "coldfire"} }

E "evergreen" { name = "Evergreen", see = {"evergreen", "evergreen_sparse", "log", "pinecone"},
  quip = "A forest! So quiet. So flammable. So... aware.",
  good = "Logs, pinecones to replant, and charcoal if you burn it standing. You need 6 charcoal for a crock pot.",
  bad  = "Forests spread fire. And some say the trees don't care for greedy people.",
  tip  = "Chop with an axe, then dig the stump for one more log. For charcoal, light a tree well away from everything you love and chop the burnt trunk.",
  more = {
    {"Replant", "Plant a pinecone for every tree. It keeps wood close to home and, rumour has it, keeps the forest polite."},
    {"What the forest does", "From day 3, any tree you fell has a small chance of waking one nearby as a Treeguard. Planting pinecones close to it can calm it down.", lock = "leif"},
  }, see_also = {"charcoal", "axe", "leif"} }

E "deciduoustree" { name = "Birchnut Tree", see = {"deciduoustree", "acorn"},
  quip = "Pretty leaves. In autumn they turn the colour of regret.",
  good = "Wood, and birchnuts. Cooked birchnuts plus berries make Trail Mix: 30 health with no meat.",
  bad  = "Fell too many and one may take it personally. These defend themselves with nuts. Laugh while you can.",
  tip  = "Raw birchnuts can be planted. Cook them over a fire before eating.", see_also = {"trailmix", "evergreen"} }

E "charcoal" { quip = "The trees' ghosts. Useful ghosts.",
  good = "6 for a Crock Pot, 2 for a Drying Rack: the two best food machines in the game.",
  bad  = "Getting it means starting a fire. Fires don't always agree about when to stop.",
  tip  = "Find 5 or 6 trees standing apart, touch one with a torch, wait, then chop the black trunks.",
  see_also = {"crockpot", "meatrack", "torch"} }

E "berrybush" { name = "Berry Bush", see = {"berrybush", "berrybush2", "berries"},
  quip = "Free snacks! Nothing is free. Listen for gobbling.",
  good = "Reliable early food, and the best crock pot filler there is: 1 meat and 3 berries make Meatballs.",
  bad  = "A Gobbler may burst out and eat every berry in sight. Berries alone will not keep you alive.",
  tip  = "Never eat a stack of raw berries (9 hunger each). Put 3 with one piece of meat for 62.5 hunger.",
  more = {
    {"Dig them up", "A shovel moves bushes to your base. They need manure before they fruit, and again after a few pickings."},
    {"The Gobbler", "Kill it before it eats. It drops 2 drumsticks, and two drumsticks with a meat and a vegetable are a Turkey Dinner: 75 hunger."},
    {"Seasons", "No berries in winter."},
  }, see_also = {"crockpot", "meatballs", "perd"} }

E "berrybush_juicy" { name = "Juicy Berry Bush", see = {"berrybush_juicy", "berries_juicy"},
  quip = "They fall on the floor the moment you look at them. Relatable.",
  good = "Three berries at once, and each fills you more than a normal one.",
  bad  = "They rot in 2 days. That's barely a snack, it's a deadline.",
  tip  = "Pick them only when a crock pot is empty and waiting.", see_also = {"berrybush", "crockpot"} }

E "carrot" { see = {"carrot", "carrot_planted"},
  quip = "It's a carrot. In the wild. Nobody asks who planted it.",
  good = "Ready to eat, and counts as a full vegetable in a crock pot. Best rabbit bait there is.",
  bad  = "Wild ones never grow back. When you've eaten them all, that is all.",
  tip  = "Save one as trap bait on a rabbit hole: one carrot can become a rabbit, and a rabbit becomes Meatballs.",
  see_also = {"trap", "rabbit", "farming"} }

E "seeds" { quip = "Future food, if birds don't get there first. Birds always get there first.",
  good = "Plant for a surprise crop, bait for birds, or 2 towards a Birdcage.",
  bad  = "Eating them is a waste: under 5 hunger each.",
  tip  = "Give a caged bird a vegetable and it returns seeds of that exact plant. That is how you choose what to farm.",
  see_also = {"birdcage", "farming"} }

E "red_mushroom" { name = "Red Cap", see = {"red_mushroom", "red_cap", "red_cap_cooked"},
  quip = "Red usually means stop. You'll eat it anyway.",
  good = "Cooked, it's harmless. In a crock pot it counts as half a vegetable, with no poison at all.",
  bad  = "Raw, it costs you 20 health. Cooked, it takes 10 sanity instead.",
  tip  = "Never eat one alone. Use it for crock pot filler: the pot removes the harm.",
  more = { {"When to pick", "Red mushrooms come up by day, green ones at dusk, blue ones at night."} },
  see_also = {"blue_mushroom", "green_mushroom", "crockpot"} }

E "green_mushroom" { name = "Green Cap", see = {"green_mushroom", "green_cap", "green_cap_cooked"},
  quip = "Eat it raw and you'll see my friends. They're dying to meet you.",
  good = "Cooked, it gives +15 sanity. One of the easiest sanity foods in the early game.",
  bad  = "Raw, it takes 50 sanity. That is a quarter of most minds.",
  tip  = "Always cook it first: one tap on a campfire. It only comes up at dusk.",
  more = { {"On purpose", "Experts eat raw ones to go insane quickly, because shadow creatures drop Nightmare Fuel. You are not there yet."} },
  see_also = {"sanity", "blue_mushroom", "nightmarefuel"} }

E "blue_mushroom" { name = "Blue Cap", see = {"blue_mushroom", "blue_cap", "blue_cap_cooked"},
  quip = "The good one! ...Mostly. Read the small print.",
  good = "Raw: +20 health. Cooked: +10 sanity. One of the most useful mushrooms there is.",
  bad  = "Raw also costs 15 sanity, and cooked costs 3 health. It always wants something back.",
  tip  = "Hurt? Eat it raw. Losing your mind? Cook it. It only comes up at night, so bring a light.",
  more = {
    {"Healing on the move", "A stack of 10 raw caps is 200 health for almost nothing. Pair them with cooked green caps to win the sanity back."},
    {"Where", "Swamps and forests on the surface. In caves there are whole forests of them."},
  }, see_also = {"green_mushroom", "healing", "sanity"} }

E "reeds" { see = {"reeds", "cutreeds"}, party = true,
  quip = "Reeds! Take every single one. I'm not joking. For once.",
  good = "4 reeds make Papyrus, for healing poultices, the Birdcage and every book. You'll want them all mid-game.",
  bad  = "You cannot dig them up and replant them. They grow in the swamp, where things live.",
  tip  = "Pick every one each time you pass. Come by day, keep moving, and don't fight in the middle of the marsh.",
  more = {
    {"What they become", "Honey Poultice: 1 papyrus and 2 honey heals 30. Birdcage: 2 papyrus. Pan Flute: 5 reeds. Blow darts: 2 each."},
    {"Never burn them", "Burnt reeds are gone forever, and a world has only so many."},
  }, see_also = {"bandage", "birdcage", "swamp"} }

E "cactus" { see = {"cactus", "oasis_cactus", "cactus_meat", "cactus_flower"},
  quip = "Hug it. Go on. Everybody does once.",
  good = "Cooked cactus flesh gives +15 sanity, and it regrows. In summer it also flowers, for a 40-health Flower Salad.",
  bad  = "Picking it hurts for 6 health unless you wear armour.",
  tip  = "Put on any body armour, pick, take it off. Cook before eating: raw flesh hurts.",
  see_also = {"sanity", "desert"} }

E "marsh_bush" { name = "Spiky Bush", see = {"marsh_bush"},
  quip = "Twigs, with a small fee. Payable in blood.",
  good = "Gives twigs when you have none left.",
  bad  = "Pricks you every time. A bad trade when you're already hurt.",
  tip  = "Skip it unless you're desperate. Ordinary saplings are free." }

E "cave_banana_tree" { name = "Cave Banana Tree", see = {"cave_banana_tree", "cave_banana"},
  quip = "Bananas. Underground. I stopped asking questions years ago.",
  good = "With ice and a twig it makes a Banana Pop: 20 health and 33 sanity.",
  bad  = "The monkeys consider them theirs. The monkeys are persuasive.",
  tip  = "Pick and leave quickly.", see_also = {"monkeybarrel"} }

E "flower_cave" { name = "Light Flower", see = {"flower_cave", "flower_cave_double", "flower_cave_triple", "lightbulb"},
  quip = "A lamp that grows. Even I was impressed.",
  good = "Light bulbs refuel lanterns, and 2 build one. With a lantern the night is just a mood.",
  bad  = "They rot in 6 days, and picking a flower puts out the light you were standing in.",
  tip  = "Have a torch in hand before you pick. Carry 10 or more bulbs on any cave trip.",
  see_also = {"lantern", "caves"} }

E "wormlight_plant" { name = "Mysterious Plant", see = {"wormlight_plant", "wormlight_lesser"},
  quip = "A glowing berry in the pitch dark. How thoughtful of someone.",
  good = "The berry makes your own body glow for a while. No lamp, both hands free.",
  bad  = "Not everything that glows down here is a plant. Some lights have an owner.",
  tip  = "Watch it for a few seconds before you reach. Real plants stay perfectly still.",
  more = { {"What the other light is", "It's the lure of a Depths Worm: 900 health and a bite of 75. If one attacks, step back, let it lunge, and hit it while it's above ground.", lock = "worm"} },
  see_also = {"worm", "lightsources"} }

E "tumbleweed" { quip = "Chase it. It's hilarious from where I'm sitting.",
  good = "A lucky dip: grass and twigs mostly, sometimes gems, gears or a blueprint.",
  bad  = "Sometimes the prize is alive. Spiders are light travellers.",
  tip  = "Get ahead of it and let it roll to you. Don't open one at low health.", see_also = {"desert"} }

E "ice" { see = {"ice", "rock_ice"},
  quip = "Water that's given up.",
  good = "The best free crock pot filler, and it cools you in summer. 1 meat and 3 ice still makes Meatballs.",
  bad  = "It melts in your pocket and makes you wet. An all-ice pot makes nothing but goop.",
  tip  = "Mine the ice glaciers and keep the ice in an Icebox. Put away 40 before summer: a flingomatic needs 15.",
  see_also = {"crockpot", "icebox", "summer"} }

E "marbletree" { name = "Marble Tree", see = {"marbletree", "marblepillar", "marble"},
  quip = "Someone built a garden here. Someone built all of this, you know.",
  good = "Marble makes Marble Armour, which stops 95% of damage.",
  bad  = "It slows you badly, and marble biomes have guards that aren't statues.",
  tip  = "Mine it whenever nothing is ticking nearby.", see_also = {"chess", "armormarble"} }

E "moonrocknugget" { name = "Moon Rock", quip = "A piece of the moon. Please don't tell her I let you have it.",
  good = "Moon Rock walls are the strongest you can build easily, and Pearl wants 10.",
  bad  = "Only arrives by meteor or from the moon's own island. Meteors do not aim politely.",
  tip  = "Break any oddly smooth boulder in the meteor field.", see_also = {"pearl"} }

E "mandrake" { see = {"mandrake_planted", "mandrake", "mandrake_active"}, pri = 62,
  quip = "Leaves on a perfectly ordinary turnip. Do pull it. I'll cover my ears.",
  good = "The rarest vegetable here. Cooked into soup it restores 100 health and 150 hunger.",
  bad  = "It has opinions about being picked, and shares them loudly, at night too.",
  tip  = "Pick it at dawn or during the day, or it follows you home singing. There are only a few in the world.",
  more = { {"Don't eat it", "Most experts save the first one for a Pan Flute, which puts a whole screen of enemies to sleep. That's worth more than any soup."} },
  see_also = {"panflute"} }

E "driftwood" { name = "Driftwood", see = {"driftwood_log", "driftwood_tall", "driftwood_small1", "driftwood_small2"},
  quip = "Wood that has already been abandoned once.",
  good = "3 logs' worth of lightness: ideal for oars and early boats.",
  bad  = "Burns out sooner than a proper log.",
  tip  = "Collect it along the lunar shore while you're there.", see_also = {"boat"} }

E "bullkelp_plant" { name = "Bull Kelp", see = {"bullkelp_plant", "kelp", "kelp_dried"},
  quip = "Sea lettuce. The sea can keep it.",
  good = "Dried on a rack it gives +10 sanity, and it counts as a vegetable in the pot.",
  bad  = "Raw it costs 10 sanity, and you'll be wet and cold getting it.",
  tip  = "Hang it on a Drying Rack.", see_also = {"meatrack"} }

E "rock_avocado_bush" { name = "Stone Fruit Bush", see = {"rock_avocado_bush", "rock_avocado_fruit"},
  quip = "Fruit you open with a pickaxe. Efficient.",
  good = "The bushes can be moved to your base, and the closed fruit never rots.",
  bad  = "Most of the fruit is just rock. Truth in advertising, at least.",
  tip  = "Harvest a big stack, mine it all at once, and cook what's ripe.", see_also = {"moonisland"} }

E "farmseeds" { name = "Weed", see = {"weed_forgetmelots", "weed_tillweed", "weed_firenettle", "weed_ivy", "forgetmelots", "tillweed", "firenettles"},
  quip = "You planted a mystery. This is the mystery.",
  good = "Tillweed makes healing salve and Forget-Me-Lots make soothing tea, so weeds aren't always a loss.",
  bad  = "They steal food from the soil, and some of them bite back.",
  tip  = "Pull them out early. Random seeds cause them, so use named seeds from a Birdcage.", see_also = {"farming", "birdcage"} }

end
