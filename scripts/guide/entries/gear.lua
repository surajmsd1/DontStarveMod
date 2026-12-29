return function(E)

-- Tools ---------------------------------------------------------------------
E "axe" { cat = "gear", see = {"axe", "goldenaxe"}, quip = "Now the forest has something to talk about.",
  good = "Chops trees, and in a pinch it hits for 27.", bad = "100 uses. It breaks when you need it.",
  tip  = "1 twig, 1 flint. Make it first, before anything else.", see_also = {"evergreen", "spear"} }
E "pickaxe" { cat = "gear", see = {"pickaxe", "goldenpickaxe"}, quip = "Rocks fear you. Only rocks.",
  good = "Opens boulders for stone, gold and flint.", bad = "Only 33 swings. Aim for the gold.",
  tip  = "2 twigs, 2 flint. A golden one lasts four times longer.", see_also = {"rock1"} }
E "shovel" { cat = "gear", see = {"shovel", "goldenshovel"}, quip = "For gardens. And graves. Often the same trip.",
  good = "Moves grass, twigs and berry bushes to your base. That's how a base feeds itself.",
  bad  = "Just 25 uses, and dug-up grass and berries need manure.",
  tip  = "Dig up 10 grass and 10 saplings before winter. Dig stumps for extra logs.", see_also = {"grass", "gravestone"} }
E "hammer" { cat = "gear", quip = "Undo. For furniture.",
  good = "Break any building and get half its materials back. Also opens abandoned things.",
  bad  = "Half is gone for good. Yes, it works on your friends' things too.",
  tip  = "Pig houses in ruins, old skeletons' camps, misplaced chests: hammer them.", see_also = {"basespots"} }
E "razor" { cat = "gear", quip = "A close shave, for once on purpose.",
  good = "Shave sleeping beefalo for wool, and beards for a life-saving effigy.", bad = "Wake a beefalo and it's the beefalo's turn.",
  tip  = "Night-time only. 3 wool from each.", see_also = {"beefalo", "resurrectionstatue"} }
E "torch" { cat = "gear", pri = 64, quip = "Fire on a stick. Don't drop it. Don't run it past the grass either.",
  good = "Light anywhere, instantly, no science: 2 grass, 2 twigs.",
  bad  = "Lasts about 75 seconds, which is barely one night. It sets things on fire, including your base.",
  tip  = "Always carry the ingredients for two. Put it away the second you reach a campfire.", see_also = {"campfire", "lightsources"} }
E "lantern" { cat = "gear", quip = "Civilisation! In a jar!",
  good = "Reusable light that never burns anything. Put it on the ground and fight beside it.",
  bad  = "Goes out after about a day's worth of night, then it needs light bulbs.",
  tip  = "3 twigs, 2 rope, 2 light bulbs. One trip into a cave gets you years of light.", see_also = {"flower_cave", "minerhat"} }
E "minerhat" { name = "Miner Hat", cat = "gear", quip = "Fireflies, trapped, on your head. For fashion.",
  good = "Light with both hands free. Refuels with light bulbs or fireflies.",
  bad  = "It takes your hat slot, so no helmet. Dangerous in a fight.",
  tip  = "Straw hat, 1 gold, 1 fireflies (catch them with a bug net at night).", see_also = {"lantern"} }
E "bugnet" { name = "Bug Net", cat = "gear", quip = "For the violent pacifist.",
  good = "Catch butterflies (plant them as flowers), bees (Bee Box) and fireflies (light).", bad = "Useless as a weapon, and 10 uses.",
  tip  = "4 twigs, 2 silk, 1 rope.", see_also = {"butterfly", "beebox"} }
E "fishingrod" { name = "Fishing Rod", cat = "gear", quip = "Sit. Wait. Contemplate your failures.",
  good = "Free food from any pond, all day.", bad = "9 catches per rod, and none in winter.", tip = "2 twigs, 2 silk. Yank when the line jerks.", see_also = {"pond", "fishsticks"} }
E "trap" { cat = "gear", quip = "Patience, with a lid.",
  good = "Catches rabbits, spiders, frogs. No science needed.", bad = "8 uses. Something else may eat your catch.",
  tip  = "Place it on the rabbit hole itself. No bait required there.", see_also = {"rabbit"} }
E "birdtrap" { name = "Bird Trap", cat = "gear", quip = "They're watching the seed. You're watching them. I'm watching you.",
  good = "A live bird for your cage. That's endless eggs and seeds.", bad = "Walk too close and they won't land.", tip = "Bait it with seeds and go 10 steps away.", see_also = {"birdcage"} }

-- Fire and light -------------------------------------------------------------
E "campfire" { cat = "gear", pri = 63, quip = "Warm, cosy, temporary. Like hope.",
  good = "Light, warmth and cooking from 3 grass and 2 logs. Charlie can't touch you beside it.",
  bad  = "Gone when it burns out. It spreads to anything close by.",
  tip  = "Build in the open. Feed it a log when it shrinks, and never let it die before dawn.", see_also = {"firepit", "torch"} }
E "firepit" { name = "Fire Pit", cat = "gear", pri = 63, quip = "Now it's a home. A cold, rocky home.",
  good = "Permanent. Fuel lasts longer in it and it won't spread fire.",
  bad  = "Won't move. Choose the spot, then build.",
  tip  = "12 rocks, 2 logs. Put it in the middle of the base and everything else around it.", see_also = {"basespots"} }
E "coldfire" { name = "Endothermic Fire", cat = "gear", see = {"coldfire", "coldfirepit"}, quip = "Fire that's cold. I made that before breakfast.",
  good = "Cools you in summer and still gives light at night.", bad = "Won't cook, and it freezes you in winter.",
  tip  = "The pit takes nitre, cut stone and electrical doodads. Build it in spring.", see_also = {"summer"} }

-- Weapons and armour -----------------------------------------------------------
E "spear" { cat = "gear", pri = 62, quip = "Pointy end towards the other person.",
  good = "34 damage for 2 twigs, 1 rope, 1 flint. Your first proper weapon.",
  bad  = "150 hits and it's done. Make the next one early.",
  tip  = "Never fight without armour as well. Weapon and Log Suit together: that's a fighter.", see_also = {"armorwood", "kiting", "hambat"} }
E "hambat" { name = "Ham Bat", cat = "gear", quip = "Beat them with dinner.",
  good = "59.5 damage when fresh, almost double a spear, and it never breaks.",
  bad  = "It rots, and gets weaker as it does.",
  tip  = "1 pig skin, 2 twigs, 2 meat. Make it on the day of the fight.", see_also = {"pigman"} }
E "tentaclespike" { name = "Tentacle Spike", cat = "gear", see = {"tentaclespike"}, quip = "Part of somebody. The best part.",
  good = "51 damage: half again as good as a spear.", bad = "100 hits, and you know where they come from.", tip = "Save it for hounds and bosses, not rabbits." }
E "nightsword" { name = "Dark Sword", cat = "gear", quip = "It whispers. Don't answer.",
  good = "68 damage. The strongest weapon you can craft cheaply.", bad = "Drains sanity as long as you hold it.", tip = "Switch to it for the fight, then put it away.", see_also = {"nightmarefuel"} }
E "armorgrass" { name = "Grass Suit", cat = "gear", quip = "You look like a haystack with ambitions.",
  good = "Blocks 60%, no science: 10 grass, 2 twigs.", bad = "Falls apart quickly.", tip = "Day-one armour. Replace it with a Log Suit as soon as you can.", see_also = {"armorwood"} }
E "armorwood" { name = "Log Suit", cat = "gear", pri = 62, quip = "Wearing a tree to avoid being killed by one.",
  good = "Blocks 80% of all damage. The most important thing you'll make in week one.",
  bad  = "It wears down, and it takes your backpack's slot.",
  tip  = "8 logs, 2 rope. Keep a spare in your bag: it saves more health than any food.", see_also = {"footballhat", "spear"} }
E "footballhat" { name = "Football Helmet", cat = "gear", pri = 62, quip = "Go team. There is no team.",
  good = "Blocks 80% and leaves your body slot free for a backpack.",
  bad  = "Needs a pig skin.", tip = "1 pig skin, 1 rope. Experts wear this and a backpack almost all the time.", see_also = {"pigman", "backpack"} }
E "armormarble" { name = "Marble Suit", cat = "gear", quip = "You are now furniture.",
  good = "Blocks 95%.", bad = "You walk like it, too: about 30% slower.", tip = "Only for enemies you don't need to dodge.", see_also = {"marbletree"} }
E "armor_sanity" { name = "Night Armour", cat = "gear", quip = "Made of nightmares. Slimming, though.",
  good = "Blocks 95% with no slowdown.", bad = "Damage it blocks takes your sanity, and so does wearing it.", tip = "Good for short, hard fights. Bring sanity food.", see_also = {"nightmarefuel"} }
E "trap_teeth" { name = "Tooth Trap", cat = "gear", quip = "Hounds, defeated by hounds. Poetry.",
  good = "60 damage each. Ten of them end a hound attack while you watch.", bad = "They need to be reset by hand, and each takes a tooth.",
  tip  = "Lay them in a tight clump and stand behind it. Whatever chases you walks over.", see_also = {"hounds"} }
E "gunpowder" { cat = "gear", quip = "My favourite kind of argument.",
  good = "200 damage to everything near it. A stack settles almost anything.", bad = "Also settles your base.", tip = "Rotten egg, charcoal, nitre. Light it with a torch and leave.", see_also = {"spoiled_food"} }
E "icestaff" { name = "Ice Staff", cat = "gear", quip = "Tell them to chill.",
  good = "Freezes enemies solid. Four or so shots stop a giant for a moment.", bad = "20 charges and no damage.", tip = "1 spear and 1 blue gem. Also puts out fires.", see_also = {"icehound"} }
E "panflute" { name = "Pan Flute", cat = "gear", quip = "A lullaby for things with teeth.",
  good = "Puts everything nearby to sleep, even many bosses. 10 uses.", bad = "Uses up a mandrake.", tip = "Play it when a fight goes wrong, then walk away or heal.", see_also = {"mandrake"} }
E "blowdart" { name = "Blow Darts", cat = "gear", see = {"blowdart_pipe", "blowdart_sleep", "blowdart_fire"}, quip = "Breathe out. Not in. OUT.",
  good = "100 damage from a safe distance.", bad = "One use each. Costs reeds, which are precious.", tip = "Save them for things that shouldn't get near you, like MacTusk.", see_also = {"walrus", "reeds"} }

-- Carrying --------------------------------------------------------------------
E "backpack" { cat = "gear", see = {"backpack", "piggyback", "icepack"}, pri = 61, quip = "More room for bad decisions.",
  good = "8 more slots for 4 grass and 4 twigs. Make it the moment you have a Science Machine.",
  bad  = "Shares the body slot with armour, and it burns with everything in it.",
  tip  = "Wear a Football Helmet with it and you're protected as well. In a big fight, drop it first.", see_also = {"footballhat", "chester"} }
E "treasurechest" { name = "Chest", cat = "gear", quip = "A place for everything. Then nothing in its place.",
  good = "9 slots for 3 boards. Moleworms and fire-loving monkeys can't touch what's inside.", bad = "Burns like the wood it is.",
  tip  = "One for food materials, one for building, one for fighting. Name them with signs.", see_also = {"icebox"} }
E "cane" { name = "Walking Cane", cat = "gear", pri = 62, quip = "Walk like a gentleman. Run like a coward.",
  good = "25% faster while you hold it, and it never wears out.", bad = "Costs a Walrus Tusk.", tip = "2 gold, 4 twigs, 1 tusk. Swap to your weapon to fight.", see_also = {"walrus"} }

-- Hats and clothes --------------------------------------------------------------
E "flowerhat" { name = "Garland", cat = "gear", quip = "Pretty. You've never looked less threatening.",
  good = "Slowly gives sanity all day. 12 petals, no science.", bad = "Wilts in 6 days.", tip = "Wear it whenever you're not fighting.", see_also = {"flower", "sanity"} }
E "strawhat" { name = "Straw Hat", cat = "gear", quip = "Very rural.", good = "A little shade in summer, and half of a Miner Hat.", bad = "Blocks no damage.", tip = "12 grass.", see_also = {"minerhat"} }
E "winterhat" { name = "Winter Hat", cat = "gear", quip = "Your ears will stay on. You're welcome.",
  good = "Twice as long before you freeze.", bad = "Needs beefalo wool.", tip = "4 wool, 4 silk. Make it by day 18.", see_also = {"winter", "beefalo"} }
E "beefalohat" { name = "Beefalo Hat", cat = "gear", quip = "Smells like a friend.",
  good = "The warmest hat you can make. In mating season the herd thinks you're one of them.", bad = "Needs a horn, so a beefalo had to go.", tip = "8 wool and 1 horn.", see_also = {"beefalo", "winter"} }
E "trunkvest_winter" { name = "Puffy Vest", cat = "gear", see = {"trunkvest_winter", "trunkvest_summer"}, quip = "Once an elephant. Now a jacket.",
  good = "Winter stops being a problem.", bad = "It wears the body slot, so no armour or backpack.", tip = "A winter koalefant trunk, wool and silk.", see_also = {"koalefant"} }
E "heatrock" { name = "Thermal Stone", cat = "gear", pri = 62, quip = "A warm rock. Your only friend in January.",
  good = "Heat it by a fire and it warms you for half a day. In summer, chill it instead.",
  bad  = "It cracks after a number of cycles, and one stone isn't enough in deep winter.",
  tip  = "10 rocks, 1 pickaxe, 3 flint. Drop it by the fire until it glows, then go. Carry it, don't bag it in the cold box.", see_also = {"winter", "summer"} }
E "umbrella" { cat = "gear", see = {"umbrella", "grass_umbrella"}, quip = "Dignity, under a dead pig.",
  good = "Keeps 90% of rain off, and gives shade in summer. A pretty one from flowers keeps off half.", bad = "Takes a hand.", tip = "Pig skin, 6 twigs, 2 silk. Make it before spring.", see_also = {"spring", "wet"} }
E "eyebrellahat" { name = "Eyebrella", cat = "gear", quip = "You're wearing his EYE. I have never respected you more.",
  good = "Total rain protection and great summer shade, hands free.", bad = "You'll need an eye. Somebody is using it.", tip = "The first thing to craft after your first winter boss.", see_also = {"deerclops"} }
E "sewing_kit" { name = "Sewing Kit", cat = "gear", quip = "Stitching. My least favourite sound.", good = "Repairs any worn hat or clothing.", bad = "8 silk and 2 teeth.", tip = "One kit has 5 uses. Use it on tusk hats and eyebrellas, not straw." }

-- Healing ----------------------------------------------------------------------
E "healingsalve" { name = "Healing Salve", cat = "gear", pri = 62, quip = "Ash, rock and spider. Rub it in.",
  good = "20 health at once, anywhere, and it never spoils.",
  bad  = "Each needs a spider gland.", tip = "2 ash, 1 rock, 1 gland. Burn some grass for ash. Carry 5.", see_also = {"spider", "healing"} }
E "bandage" { name = "Honey Poultice", cat = "gear", quip = "Sticky, sweet, medically questionable.",
  good = "30 health, never spoils, stacks to 40.", bad = "Costs papyrus, so reeds.", tip = "1 papyrus, 2 honey.", see_also = {"reeds", "beebox"} }
E "reviver" { name = "Telltale Heart", cat = "gear", pri = 64, quip = "Give somebody your heart. Literally. It's crafted from it.",
  good = "Brings a dead friend back, anywhere. Whoever uses it gets 80 sanity.", bad = "Making one takes 40 of your health. The revived lose some maximum health.",
  tip  = "3 grass, 1 spider gland. Keep one at base before anyone needs it.", see_also = {"ghosthelp"} }
E "amulet" { name = "Life Giving Amulet", cat = "gear", pri = 64, quip = "A second chance. You'll waste it magnificently.",
  good = "Wear it and it slowly turns hunger into health. Die with it on and you can get straight back up.",
  bad  = "Uses the body slot.", tip = "3 gold, 2 nightmare fuel, 1 red gem.", see_also = {"nightmarefuel", "ghosthelp"} }
E "resurrectionstatue" { name = "Meat Effigy", cat = "gear", quip = "A you-shaped pile of meat. The likeness is uncanny.",
  good = "When you die, touch it to live again.", bad = "Building it uses 40 health, and it works once.", tip = "4 boards and 4 beard hair. Webber and Wilson grow the hair themselves.", see_also = {"ghosthelp"} }
E "lifeinjector" { name = "Booster Shot", cat = "gear", quip = "This will only hurt until you die again.", good = "Restores maximum health lost by being revived.", bad = "Doesn't heal wounds.", tip = "Use it after a run of deaths when your health bar has a black bit.", see_also = {"ghosthelp"} }

-- Buildings --------------------------------------------------------------------
E "researchlab" { name = "Science Machine", cat = "gear", pri = 66, quip = "It goes bing. Now you may think.",
  good = "Unlocks rope, spears, Log Suits, backpacks and crock pots. The door to everything.",
  bad  = "You must stand next to it to learn. Things you've made once can be made anywhere.",
  tip  = "1 gold, 4 logs, 4 rocks. Carry the materials: build it wherever you are, craft one of each, move on.",
  more = { {"Learn, then leave", "Anything you craft once is yours for good. Make a backpack, a spear and a Log Suit on your first visit and you never need to run back."} },
  see_also = {"backpack", "spear", "crockpot", "researchlab2"} }
E "researchlab2" { name = "Alchemy Engine", cat = "gear", pri = 64, quip = "Louder. Smarter. Unlike some.",
  good = "Icebox, Birdcage, Thermal Stone, Football Helmet, tents: the mid-game.", bad = "Costs 2 electrical doodads, so gold and stone.",
  tip  = "4 boards, 2 cut stone, 2 doodads. Aim for it by day 10.", see_also = {"icebox", "birdcage", "footballhat"} }
E "researchlab4" { name = "Prestihatitator", cat = "gear", see = {"researchlab4"}, quip = "MY hat trick. You're using it wrong.",
  good = "The first magic station: amulets, staffs, dark swords.", bad = "Costs four live rabbits. They don't come back.", tip = "4 boards, 4 rabbits, 1 top hat.", see_also = {"nightmarefuel", "researchlab3"} }
E "researchlab3" { name = "Shadow Manipulator", cat = "gear", see = {"researchlab3"}, quip = "Oh, now you're touching my things.",
  good = "Top magic: teleporting, dark swords, bat bats.", bad = "Standing near it is unpleasant for the mind.", tip = "3 living logs, 1 purple gem, 7 nightmare fuel.", see_also = {"nightmarefuel"} }
E "icebox" { name = "Icebox", cat = "gear", pri = 63, quip = "Cold storage for warm corpses.",
  good = "Food lasts twice as long. Everything you cook becomes worth making.", bad = "Needs a gear, so something ticking had to die.",
  tip  = "2 gold, 1 gear, 1 cut stone. Put it next to the crock pots. Cooked dishes and ice first.", see_also = {"gears", "crockpot"} }
E "meatrack" { name = "Drying Rack", cat = "gear", pri = 62, quip = "Laundry day. The laundry is meat.",
  good = "Turns meat into jerky that heals health AND sanity, and keeps 20 days.", bad = "Stops while it rains. Birds aren't a problem, but friends are.",
  tip  = "Build 6 side by side. Fill them each morning. 3 twigs, 2 charcoal, 3 rope.", see_also = {"jerky", "charcoal"} }
E "birdcage" { name = "Birdcage", cat = "gear", pri = 62, quip = "He's learned three words. All of them are 'help'.",
  good = "Cooked meat in, egg out. Vegetable in, seeds out. The best engine a base can have.",
  bad  = "The bird can starve or be bored to death. Feed it now and then.",
  tip  = "2 papyrus, 6 gold, 2 seeds, plus a caught bird. Feed it cooked monster meat: endless eggs from rubbish.", see_also = {"perogies", "monstermeat", "farming"} }
E "tent" { cat = "gear", see = {"tent", "bedroll_straw", "bedroll_furry", "portabletent"}, pri = 62, quip = "Nap time. I'll keep watch. Trust me.",
  good = "One night restores a huge amount of health and sanity.",
  bad  = "Costs hunger, about a full day's worth. Go to bed fed.",
  tip  = "6 silk, 4 twigs, 3 rope. 15 uses. In summer use a Siesta Lean-to by day instead.", see_also = {"healing", "sanity"} }
E "siestahut" { name = "Siesta Lean-to", cat = "gear", quip = "Sleeping by day. How decadent.", good = "Restores sanity and health in the daytime and cools you off, for less hunger than a tent.", bad = "Daytime only.", tip = "Build one for summer.", see_also = {"summer", "tent"} }
E "beebox" { name = "Bee Box", cat = "gear", quip = "Tiny servants. Pay them in flowers.",
  good = "Up to 6 honey every few days. Honey means healing.", bad = "The bees come out when you harvest, and they're cross. In spring they're always cross.",
  tip  = "Place it with at least 6 flowers around. Harvest at dusk or in winter, when they stay in.", see_also = {"honey", "butterfly", "bandage"} }
E "lightning_rod" { name = "Lightning Rod", cat = "gear", quip = "Hit THIS, not me.", good = "Saves your base from burning down in a storm.", bad = "None. Suspicious, I know.", tip = "4 gold, 1 cut stone. Build it before spring.", see_also = {"spring"} }
E "firesuppressor" { name = "Ice Flingomatic", cat = "gear", see = {"firesuppressor"}, quip = "It throws snowballs at fire. And at your campfire. And at your dinner.",
  good = "Puts out summer fires by itself.", bad = "It also hits your campfire. Keep the fire outside its range.", tip = "2 gears, 15 ice, 2 doodads. Needs fuel. Turn it off outside summer.", see_also = {"summer", "gears"} }
E "farm" { name = "Farm Soil", cat = "gear", see = {"farm_plow_item", "farm_soil", "farm_hoe", "wateringcan"}, pri = 60, quip = "Digging in the dirt. You're a natural.",
  good = "Whole fields of the best cooking ingredients, for free, forever.", bad = "Plants want water, food, company and the right season. Needy.",
  tip  = "Plant 4 or more of the same crop together, and mix three crops that feed each other.", see_also = {"farming"} }

end
