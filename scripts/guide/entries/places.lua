return function(E)

-- `tile` entries fire when you stand on that ground. `road` when you step on a path.
E "road" { name = "The Cobbled Path", cat = "place", see = {}, when = function(s) return s.road and s.t > 40 end, party = true, pri = 78,
  quip = "Oh, you found a cobbled path. It might lead to a king. Which way? I know. I'm not saying.",
  good = "Paths link the big places, often a pig village or the Pig King. You also walk faster on them.",
  bad  = "One direction is wrong. It's usually the one you pick.",
  tip  = "Follow it all the way in one direction before turning back. Flint tends to lie beside it. If you find the Pig King, you've found one of the best base spots in the game.",
  more = { {"Reading the map", "Open the map (M). Paths show up as pale lines. An end that vanishes into fog is worth more than one you can already see."} },
  see_also = {"pigking", "pighouse", "basespots", "maphelp"} }

E "pigking" { name = "The Pig King", cat = "place", party = true, pri = 84,
  quip = "Behold: a pig who does nothing all day and is adored for it. My hero.",
  good = "Trades gold for meat, fish, eggs and silly trinkets. Safe, central, and full of helpers: a superb base spot.",
  bad  = "He won't take monster meat for gold, and his pigs turn nasty on a full moon.",
  tip  = "Dig up graves for trinkets and bring them here: some are worth many gold each. Settle about one screen away.",
  more = {
    {"What pays best", "Trinkets first, then any proper meat. One rabbit's meat for one gold is a fine rate in the first week."},
    {"The game", "He sometimes hands over a Pig Token. Give it back to him in daylight and his wrestlers come out: grab the gold they fight over. Bring empty pockets, and clear the area first."},
  }, see_also = {"goldnugget", "gravestone", "basespots"} }

E "swamp" { name = "The Swamp", cat = "place", see = {"marsh_tree"}, tile = {"MARSH"}, party = true, pri = 83,
  quip = "The marsh! A lot of people die here. I wouldn't stand still.",
  good = "Reeds, and they grow nowhere else. You'll want every one of them.",
  bad  = "Very dangerous. Things live here that you won't see until it's too late.",
  tip  = "Visit in daylight, keep to the edge, keep moving, grab reeds, get out.",
  more = {
    {"The thing you can't see", "It's tentacles. They sit under the mud, wait for footsteps and hit for 34 a time. Listen for rumbling, and never pause to craft or sort your bag here.", lock = "tentacle"},
    {"For Wurt", "This is home. Merms are your family, the marsh doesn't slow you down, and you can build houses for them."},
  }, see_also = {"reeds", "merm", "tentacle"} }

E "savanna" { name = "The Savanna", cat = "place", see = {}, tile = {"SAVANNA"}, party = true, pri = 60,
  quip = "Grass as far as the eye can see. Something large is chewing it.",
  good = "All the grass you'll ever need, rabbit holes everywhere, and usually beefalo. One of the best base spots.",
  bad  = "Few trees, so bring wood. Dry grass and summer do not mix.",
  tip  = "Settle where the savanna meets a forest: grass and rabbits on one side, logs on the other.",
  see_also = {"beefalo", "rabbit", "basespots"} }

E "forest" { name = "The Forest", cat = "place", see = {}, tile = {"FOREST"}, pri = 40,
  quip = "Trees, trees, and the feeling of being counted.",
  good = "Wood, charcoal, mushrooms and berries.", bad = "Spider dens like it here, and one spark takes the lot.",
  tip  = "Good to visit, poor to live in. Settle at the edge.", see_also = {"evergreen", "spiderden"} }

E "birchwood" { name = "Birchnut Forest", cat = "place", see = {}, tile = {"DECIDUOUS"}, party = true, pri = 60,
  quip = "Autumn colours all year. Well, until it isn't.",
  good = "Often home to pigs or Catcoons, with plenty of wood, berries and mushrooms. Cosy base country.",
  bad  = "In spring everything here gets grumpy.", tip = "Look for the Pig King: this is where he likes to sit.", see_also = {"pigking", "deciduoustree"} }

E "rockyland" { name = "Rocky Land", cat = "place", see = {}, tile = {"ROCKY"}, party = true, pri = 60,
  quip = "Rocks. More rocks. A bird with a grudge.",
  good = "Gold, flint and stone in one place. Fill up once and you're set for two weeks.",
  bad  = "Nothing to eat except Tallbird eggs, and the Tallbird has views on that.",
  tip  = "Bring 2 pickaxes and take the gold-veined rocks first.", see_also = {"rock1", "tallbird"} }

E "desert" { name = "The Desert", cat = "place", see = {}, tile = {"DESERT_DIRT"}, party = true, pri = 70,
  quip = "Sun, sand, and dogs. So many dogs.",
  good = "Cactus for sanity, tumbleweeds for luck, volt goats for weapons.",
  bad  = "Hound mounds. And a corner of it belongs to something enormous. You'll feel the heat.",
  tip  = "Run through with a weapon, pick cactus, chase tumbleweeds, sleep elsewhere.",
  see_also = {"cactus", "tumbleweed", "houndmound"} }

E "chessland" { name = "Chequered Ground", cat = "place", see = {}, tile = {"CHECKER"}, party = true, pri = 84,
  quip = "Do you play? They do. You're a pawn.",
  good = "Gears, marble, and sometimes a wooden thing I'd rather you didn't touch.",
  bad  = "Anything ticking will try to kill you.",
  tip  = "Go in with a Log Suit, a spear and healing, wake them one at a time.", see_also = {"chess", "gears"} }

E "meadow" { name = "The Grasslands", cat = "place", see = {}, tile = {"GRASS"}, pri = 38,
  quip = "Green, sunny, harmless. I hate it here.",
  good = "Flowers, butterflies, bees, berries: everything a first week needs.",
  bad  = "Bees guard their hives, and there's a red kind.",
  tip  = "Gather here all of day one.", see_also = {"butterfly", "berrybush", "bee"} }

E "wormhole" { cat = "place", party = true, pri = 82, quip = "It looks like a mouth. It IS a mouth. Jump in!",
  good = "It leads to another far place in seconds, and always the same one. A free road.",
  bad  = "Costs 15 sanity each time. What's on the other side might be hungry too.",
  tip  = "Jump once in daylight with a torch in your bag, then check the map. Two joined worms can cut a day off a journey.", see_also = {"sanity", "tower"} }

E "sickwormhole" { name = "Sick Wormhole", cat = "place", see = {"wormhole_limited_1"}, party = true, pri = 82, quip = "This one isn't feeling well. Don't be sick in it.",
  good = "Works like any other worm.", bad = "It dies after one use. There is no way back through it.", tip = "Carry what you need to live on the other side." }

E "gravestone" { name = "Graveyard", cat = "place", see = {"gravestone", "mound"}, party = true, pri = 72,
  quip = "Shh. They're sleeping. Do bring a shovel.",
  good = "Dig the mounds: trinkets the Pig King pays gold for, sometimes gems or an amulet.",
  bad  = "Each grave costs 10 sanity, and now and then somebody sits up.",
  tip  = "Dig 5 in daylight, then eat something soothing.", see_also = {"pigking", "ghost"} }

E "touchstone" { name = "Touch Stone", cat = "place", see = {"resurrectionstone"}, party = true, pri = 85,
  quip = "Four pig heads on sticks. A warm welcome, technically.",
  good = "Touch it as a ghost and you live again. Remember where it is!",
  bad  = "It works once for each player. Then it's just decor.",
  tip  = "Nothing to do now. Just note it on the map. The pig heads can be hammered for skin and twigs.", see_also = {"ghosthelp"} }

E "cave_entrance" { name = "Sinkhole", cat = "place", see = {"cave_entrance", "cave_entrance_open"}, party = true, pri = 82,
  quip = "A plugged hole. Somebody plugged it for a reason. Got a pickaxe?",
  good = "The caves: light bulbs, rare food, ancient treasure. Half the game is down there.",
  bad  = "Mine it open and bats come out every dusk. Below, it is always dark.",
  tip  = "Not in week one. Return with a lantern, armour, a weapon, food and 10 light bulbs' worth of light.",
  see_also = {"caves", "bat", "lantern"} }

E "maxwellstatue" { name = "Maxwell Statue", cat = "place", see = {"statuemaxwell"}, party = true, pri = 74,
  quip = "Such a handsome fellow. Put the pickaxe down.",
  good = "Marble, if you're a vandal.",
  bad  = "Clockwork soldiers often stand near it. And I'll remember this.",
  tip  = "Look for other statues around it before mining.", see_also = {"chess", "marbletree"} }

E "harpstatue" { name = "Harp Statue", cat = "place", see = {"statueharp"}, party = true, pri = 60, quip = "She used to play. She lost her head over it.",
  good = "Marble for a fine suit.", bad = "Nothing. This time I mean it.", tip = "Mine it: 1 pickaxe is plenty.", see_also = {"armormarble"} }

E "suspiciousmarble" { name = "Suspicious Marble", cat = "place", see = {"sculpture_rookbody", "sculpture_bishopbody", "sculpture_knightbody", "sculpture_rooknose", "sculpture_bishophead", "sculpture_knighthead"}, party = true, pri = 80,
  quip = "Broken statues. The missing bits are about somewhere. No reason. Just saying.",
  good = "Put them back together and you'll get something no crafting table can give you.",
  bad  = "Some things were broken on purpose.",
  tip  = "Carry each heavy piece to its body, slowly. Then wait for a night with no moon, or a full one. Bring your best gear.",
  more = { {"What happens", "On a new or full moon the mended statues tick and shake. Mine one and its Shadow chess piece breaks out. Each one you kill makes the others stronger, in three steps. The last one drops a Shadow Atrium, key to the deepest fight in the caves.", lock = "shadowchess"} } }

E "shadowchess" { name = "Shadow Pieces", cat = "creature", see = {"shadow_rook", "shadow_bishop", "shadow_knight"}, pri = 96, secret = true, party = true,
  quip = "Oh, you woke my BEST set. I'm moved. You should also move.",
  good = "Night Armour and Dark Swords from the second form, and a Shadow Atrium from the third.",
  bad  = "They get stronger each time one falls. The third form of each is a boss in its own right.",
  tip  = "Kill the Knight first, then the Bishop, and leave the Rook for last. Bring 2 sets of armour and Pierogi.", see_also = {"suspiciousmarble", "perogies"} }

E "stagehand" { cat = "place", see = {"stagehand", "endtable"}, party = true, pri = 72, quip = "It's just a table. Tables don't move. Look away for a second.",
  good = "Hammer it many, many times and it gives you the End Table blueprint.", bad = "It walks at night, following any light.",
  tip  = "Harmless. Creepy, but harmless." }


E "moonbase" { name = "Moon Stone", cat = "place", see = {"moonbase"}, party = true, pri = 80, quip = "A broken altar to the moon. She does love attention.",
  good = "Repair it with moon rock and set a Star Caller's Staff in it on a full moon: guard it all night and it becomes a Moon Caller's Staff.",
  bad  = "Half the forest's werepigs and hounds turn up to stop you.",
  tip  = "A project for a prepared group, not for week two.", see_also = {"fullmoon"} }

E "oasis" { name = "The Oasis", cat = "place", see = {"oasislake"}, party = true, pri = 80, quip = "A lake in a desert. It's real. This time.",
  good = "The only water with fish in summer, and one of them holds blueprints. Sandstorms don't reach it.",
  bad  = "The desert around it is unbearable in summer without goggles.",
  tip  = "Fish here all summer. Crumpled packages contain goggles and other plans.", see_also = {"summer", "antlion"} }

E "tower" { name = "Lookout Tower", cat = "place", see = {"lookouttower"}, party = true, pri = 86, quip = "Climb up! See everything you'll never survive!",
  good = "Left-click to scout: fly over the land and fill in your map. Right-click to travel to any tower you've found.",
  bad  = "Travelling costs sanity. Do it twice in a row and check your brain.",
  tip  = "Find a second tower early. Two towers are a free road across the world.", see_also = {"maphelp", "sanity"} }

E "beequeenhive" { name = "Gigantic Beehive", cat = "place", see = {"beequeenhive", "beequeenhivegrown"}, party = true, pri = 85, quip = "Big hive. Big honey. Big... never mind. Use a hammer.",
  good = "A wealth of honey sits under that lump.", bad = "Hives have a management. This one's management is enormous.",
  tip  = "Don't hammer it. Not until you've read a certain page about bees and brought friends.", see_also = {"beequeen"} }

E "dragonflylair" { name = "Magma Fields", cat = "place", see = {"lava_pond", "lava_pond_rock"}, party = true, pri = 88, quip = "Is it warm here or is it YOU, about to be on fire?",
  good = "Free heat in winter if you stay at the very edge.", bad = "It's somebody's bedroom. She's a light sleeper with a heavy temper.",
  tip  = "Turn around. Walk, don't run. Mark it on the map.", see_also = {"dragonfly"} }

E "klaussack" { name = "Loot Stash", cat = "place", see = {"klaus_sack"}, party = true, pri = 87, quip = "A big sack in the snow, locked. Somebody must have dropped it. Try a key! Any key!",
  good = "The richest loot of the winter is inside.", bad = "The owner comes back when you touch it with the wrong key.",
  tip  = "No-Eyed Deer shed antlers in winter, and an antler fits the lock. It never opens it, though. It just rings the bell. Only the owner carries the real key.", see_also = {"klaus"} }

E "portal" { name = "The Florid Postern", cat = "place", see = {"multiplayer_portal"}, pri = 45, quip = "The way in. There's no way out, but there IS a door.",
  good = "Your friends arrive here, and on some servers ghosts can come back to life at it.", bad = "Nothing useful grows near it for long.",
  tip  = "Agree with friends to meet here on day 2.", see_also = {"ghosthelp"} }

E "junkyard" { name = "Junk Yard", cat = "place", see = {"junk_pile", "junk_pile_big"}, party = true, pri = 82, quip = "One man's rubbish is another man's... is that pile breathing?",
  good = "Dig for scrap, gears and odd machines.", bad = "Somebody lives here and he's not house-trained.", tip = "Search the small piles. Leave the great big one alone until you're strong.", see_also = {"daywalker2"} }

-- Underground -----------------------------------------------------------------
E "caves" { name = "The Caves", cat = "place", see = {}, when = function(s) return s.cave end, party = true, pri = 90,
  quip = "Welcome downstairs. The light switch is broken. There is no light switch.",
  good = "Light bulbs, glow berries, bunnymen, and the ancient ruins with the best gear in the game.",
  bad  = "Always dark. Depths Worms replace hounds, and shadows drain your mind.",
  tip  = "Never be on your last light. Note where the exit is before you explore.",
  more = {
    {"Packing list", "Lantern and 10 light bulbs, torch materials, Log Suit, helmet, spear or better, 5 healing items, 5 days of food, no loose meat (bunnymen)."},
    {"Time still exists", "Light shafts fade at dusk and night. Seasons are softer here: caves are a decent place to sit out summer."},
    {"The layers", "Near stairs: mushroom forests, light flower fields and rabbit villages. Deeper: rock lobsters, bat country. Deepest: the ruins."},
  }, see_also = {"flower_cave", "lantern", "bunnyman", "ruins"} }

E "ruins" { name = "The Ruins", cat = "place", see = {"ancient_altar", "ancient_altar_broken", "ruins_statue_head", "ruins_statue_mage", "nightmarelight"}, tile = {"BRICK", "TILES", "TRIM"}, party = true, pri = 91,
  quip = "They were cleverer than you. Look how that went.",
  good = "Thulecite, gems and the ancient station: the best armour, weapons and staffs before the late game.",
  bad  = "Lights turn red in a cycle, and then shadows pour out for anyone, sane or not.",
  tip  = "When the lamps glow, back into a corner or leave. Mine statues for gems, and clockworks for gears.",
  more = { {"What people come for", "Thulecite Crown and Suit (90% block), a club of 59.5 damage with 200 uses, and yellow and orange gems for permanent light and speed."},
           {"The keeper", "Somewhere in the labyrinth waits a one-horned beast. Its horn opens the richest chest here.", lock = "minotaur"} },
  see_also = {"minotaur", "nightmarecreature", "chess"} }

E "mushforest" { name = "Mushroom Forest", cat = "place", see = {"mushtree_tall", "mushtree_medium", "mushtree_small"}, party = true, pri = 65, quip = "Trees that aren't trees. Don't lick the glow.",
  good = "Natural light, wood, and caps of all colours.", bad = "The blue part is home to spiders on the ceiling.", tip = "Chop one for logs and a mushroom: both at once.", see_also = {"blue_mushroom", "cavespiders"} }

E "atrium" { name = "The Atrium", cat = "place", see = {"atrium_gate", "atrium_statue"}, party = true, pri = 92, quip = "That's far enough. I mean it, this time I mean it.",
  good = "The end of the ancient story.", bad = "The end of you, if you come in week five.", tip = "Needs a Shadow Atrium and a whole set of old bones. This is a finish line.", see_also = {"stalker_atrium"} }

E "archive" { name = "The Archives", cat = "place", see = {"archive_centipede", "archive_switch", "archive_moon_statue", "archive_orchestrina_main"}, party = true, pri = 85, quip = "A library. Shh. The security system is also asleep.",
  good = "Knowledge you can't find elsewhere: astral detectors and moon plans.", bad = "Turn the power on and the guards wake as well.", tip = "Three switches need gems. Follow the glowing floor for the puzzle.", see_also = {"caves"} }

-- The sea and the moon ----------------------------------------------------------
E "boat" { name = "Going to Sea", cat = "place", see = {"boat", "boat_item", "seafaring_prototyper"}, party = true, pri = 80,
  quip = "Four boards and a dream. The sea has eaten better.",
  good = "Reaches the moon's island, a lonely old crab, salt and enormous fish.",
  bad  = "Rocks make holes, holes sink boats, and winter seas are freezing.",
  tip  = "Think Tank (4 boards), then a raft kit (4 boards), 2 oars, 2 boat patches, a torch, food for 5 days. Follow the shoreline first.",
  more = { {"First improvements", "A mast and an anchor, a steering wheel, then a lightning conductor. A crock pot on board pays off."},
           {"Where to?", "Most first trips are for the Lunar Island: a big circle of pale land somewhere offshore. Pearl's little island is another: listen for grumbling."} },
  see_also = {"moonisland", "pearl", "saltstack"} }

E "saltstack" { name = "Salt Formation", cat = "place", see = {"saltstack", "saltrock"}, party = true, pri = 70, quip = "Lick it. That one's actually fine.",
  good = "10 salt, a blue gem and a cut stone make a Salt Box, where raw food lasts four times as long.", bad = "Cookie Cutters live here. They eat boats.", tip = "Moor, mine quickly, leave.", see_also = {"icebox", "cookiecutter"} }

E "cookiecutter" { name = "Cookie Cutter", cat = "creature", pri = 85, quip = "Cute teeth. In your floor.",
  good = "Shells patch boats and make a decent floating helmet. Pearl wants 10.", bad = "Bites holes in the hull.", tip = "They leap onto the deck: hit them there, then patch.", see_also = {"boat", "pearl"} }

E "shark" { name = "Rockjaw", cat = "creature", pri = 92, quip = "Just when you thought it was safe.", good = "A great deal of fish meat.", bad = "1000 health, and it jumps aboard.",
  tip  = "Throw fish overboard and row away, or fight it when it's flopping on deck.", see_also = {"boat"} }

E "gnarwail" { cat = "creature", pri = 85, quip = "A unicorn of the sea. It uses the horn as you'd expect.", good = "Feed it fish and it helps you hunt.", bad = "Spears your boat from below when angry.", tip = "Give it a fish. Don't fight it.", see_also = {"boat"} }

E "squid" { name = "Skittersquid", cat = "creature", pri = 82, quip = "Glowing eyes on dark water. How romantic.", good = "Glow lures, and their light at night.", bad = "Spit ink in your face so you can't see.", tip = "They like fish more than you. Fight near a lantern.", see_also = {"boat"} }

E "moonisland" { name = "Lunar Island", cat = "place", see = {"moon_tree", "moonglass_rock", "hotspring", "moon_fissure"}, tile = {"METEOR", "PEBBLEBEACH"}, party = true, pri = 90,
  quip = "She's pretty, isn't she? She can hear you thinking.",
  good = "Glass weapons, stone fruit, hot springs, and the first step to the greatest fight above ground.",
  bad  = "Sanity runs backwards here. Too calm and the locals knock you unconscious.",
  tip  = "Don't bring sanity food. Take moon shards, stone fruit bushes and driftwood home. Look for heavy glowing pieces of an altar.",
  see_also = {"gestalt", "rock_avocado_bush", "alterguardian"} }

E "monkeyisland" { name = "Moon Quay", cat = "place", see = {"monkeyhut", "monkeyqueen", "powder_monkey"}, tile = {"MONKEY_GROUND"}, party = true, pri = 86, quip = "Pirates. Monkeys. Monkey pirates. I'm not even in charge any more.",
  good = "The Queen trades bananas for boat blueprints: cannons, docks and masts.", bad = "Loot their cursed trinkets and you'll slowly become one of them.", tip = "Bring bananas. Don't pick up beads.", see_also = {"boat"} }

E "sharkisland" { name = "Ice Floe", cat = "place", see = {"sharkboi"}, party = true, pri = 85, quip = "Somebody cut a neat round hole in the ice. Go on. Lean over.", good = "The best winter fishing anywhere.", bad = "You're fishing in somebody's pond.", tip = "Fish with a good rod. If somebody large challenges you, he's fair about it: he stops when beaten." }

end
