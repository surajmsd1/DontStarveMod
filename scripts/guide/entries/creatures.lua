-- Things that move. pri 88+ means dangerous: it may interrupt a calmer tip.
return function(E)

E "rabbit" { cat = "creature", see = {"rabbit", "rabbithole", "smallmeat"},
  quip = "Don't look into its eyes. Look at its thighs.",
  good = "Endless meat, one trap at a time. Holes refill every day.",
  bad  = "Too fast to chase. And if your mind is slipping, they stop looking like rabbits.",
  tip  = "Put a trap right on top of the hole (2 twigs, 6 grass, no science). It will walk in by itself.",
  more = {
    {"Daily routine", "Four traps on four holes feed one person. Check them at midday and at dusk."},
    {"Dinner", "1 morsel and 3 berries in a crock pot: Meatballs, 62.5 hunger. Best trade in the game."},
    {"Black and hairy?", "When you're insane, rabbits turn into Beardlings. They drop beard hair and nightmare fuel. It's you that changed, not them."},
  }, see_also = {"trap", "meatballs"} }

E "perd" { name = "Gobbler", cat = "creature", quip = "It's here for the berries. You're here for it. Circle of life.",
  good = "Drops 2 drumsticks. Two of those in a pot with meat and a vegetable make a Turkey Dinner.",
  bad  = "It eats every berry it reaches and outruns you.",
  tip  = "Let it stop at a bush, then attack. Chasing it is a waste of a day.", see_also = {"berrybush"} }

E "crow" { name = "Birds", cat = "creature", see = {"crow", "robin", "robin_winter", "puffin", "canary"},
  quip = "They're watching you. They report to nobody. Probably.",
  good = "They leave seeds, and a caged one turns meat into eggs and vegetables into seeds.",
  bad  = "Killing them is naughty, and they fly the second you run at them.",
  tip  = "Craft a Bird Trap (4 silk, 3 twigs), bait it with seeds and walk away.", see_also = {"birdcage", "seeds"} }

E "mole" { name = "Moleworm", cat = "creature", see = {"mole", "molehill"},
  quip = "A small thief with a big heart. The heart is edible.",
  good = "Worth half a meat in a pot, and its den hides everything it has stolen.",
  bad  = "It takes flint, gold and rocks you leave on the ground. Any mineral. All of them.",
  tip  = "Keep minerals in chests. Wait until it pops up, then hit it, or dig up its burrow.", see_also = {"treasurechest"} }

E "bee" { cat = "creature", see = {"bee", "beehive"}, pri = 60,
  quip = "Busy, humble, and armed.",
  good = "Leave them be and they leave you be. Honey never truly goes off and heals 3 a piece.",
  bad  = "Hit one and its friends join in, 10 damage each. Hives hold plenty of friends.",
  tip  = "Catch 4 with a bug net (never hit them) and build a Bee Box beside flowers.",
  more = {
    {"Robbing a hive", "Wear armour, hit the hive, run in a wide circle and come back. The hive drops honey and 1 honeycomb, which you need for a Bee Box."},
    {"In spring", "Every bee turns angry and attacks on sight. Harvest boxes in winter, when they stay inside."},
  }, see_also = {"beebox", "honey", "killerbee"} }

E "killerbee" { name = "Killer Bees", cat = "creature", see = {"killerbee", "wasphive"}, pri = 88,
  quip = "Red ones. Red bad. Even I back away slowly.",
  good = "Their stingers make blow darts. That's the whole list.",
  bad  = "They attack on sight, in a swarm, and several hits land at once. Beginners die here.",
  tip  = "Don't fight. Run in a straight line and keep going until the buzzing stops.", see_also = {"kiting"} }

E "honey" { see = {"honey", "honeycomb"},
  quip = "Bee vomit! And yet, delicious.",
  good = "Heals, sweetens recipes and lasts 40 days. With papyrus it becomes a 30-health poultice.",
  bad  = "Raw it barely fills you. Put it to work instead.",
  tip  = "1 honey and 1 meat with any filler cooks into Honey Nuggets; more meat gives Honey Ham (30 health, 75 hunger).",
  see_also = {"beebox", "honeyham", "bandage"} }

E "spider" { cat = "creature", see = {"spider"}, pri = 86,
  quip = "Eight legs, no manners. They come out at dusk and bring everybody.",
  good = "Silk, monster meat and spider glands. The glands heal 8 each on the spot.",
  bad  = "100 health, 20 damage, and never alone for long. Three at once can kill a beginner.",
  tip  = "Lure them one at a time from the edge of the web. Wait for the lunge, step back, then hit twice.",
  more = {
    {"The rhythm", "They jump, miss, and pause. That pause is two free hits. With a spear a spider takes three hits."},
    {"What the web does", "Stepping on webbing slows you and wakes the nest. Fight on bare ground."},
    {"Save the glands", "1 gland, 2 ash and 1 rock make a Healing Salve worth 20 health."},
  }, see_also = {"spiderden", "healingsalve", "kiting"} }

E "spiderden" { name = "Spider Den", cat = "place", see = {"spiderden", "spiderden_2", "spiderden_3"}, pri = 80, party = true,
  quip = "A lovely nursery. It gets bigger. It gets much, much bigger.",
  good = "A steady supply of silk, meat and healing glands, if you visit on your own terms.",
  bad  = "Dens grow with time. Leave one long enough and something comes out that isn't small.",
  tip  = "Don't build near one. Farm the spiders at the edge in daylight, and note it on the map.",
  more = { {"What a full-grown den does", "A tier 3 den can walk off as a Spider Queen: 2500 health and 80 a hit. Shave or destroy dens before then, or let her fight your enemies.", lock = "spiderqueen"} },
  see_also = {"spider", "spiderqueen"} }

E "silk" { quip = "Spun with love. And venom.",
  good = "Bird traps, bug nets, tents, winter hats. 12 or so opens a lot of recipes.",
  bad  = "It only comes from spiders, and spiders only come in groups.",
  tip  = "First buys: Bird Trap (4), then Bug Net (2), then a Tent (6).", see_also = {"tent", "bugnet"} }

E "spidergland" { name = "Spider Gland", quip = "Squeeze it on the wound. Don't think about it.",
  good = "Heals 8 instantly, even mid-fight. Two ash and a rock turn it into a 20-health salve.",
  bad  = "Used raw, you're throwing away more than half the healing.",
  tip  = "Hold on to them until you can make salves, unless you're about to die.", see_also = {"healingsalve"} }

E "monstermeat" { see = {"monstermeat", "cookedmonstermeat"},
  quip = "Purple meat. Nature's way of asking 'are you sure?'",
  good = "In a crock pot, ONE piece with real food is perfectly safe. It's also free bird feed.",
  bad  = "Eaten raw: minus 20 health, minus 15 sanity. Two pieces in one pot make Monster Lasagna, which is just as bad.",
  tip  = "The golden rule: one monster meat per pot, never two. 1 monster meat and 3 berries makes good Meatballs.",
  more = {
    {"Turn it into eggs", "Cook it, then hand it to a caged bird. One cooked monster meat becomes one egg, forever. That's an endless egg machine."},
    {"Dry it", "On a Drying Rack it becomes Monster Jerky: only minus 3 health and minus 5 sanity."},
    {"Webber's treat", "Webber can eat it freely. Nobody else should."},
  }, see_also = {"crockpot", "birdcage", "meatballs"} }

E "meat" { quip = "Proper meat. Try not to eat it like an animal.",
  good = "The best ingredient you'll handle. One piece can carry a whole pot of filler.",
  bad  = "Raw, it costs 10 sanity and wastes most of its value.",
  tip  = "Don't roast it. 1 meat, 3 filler: Meatballs. 3 meat, 1 filler: Meaty Stew, 150 hunger. Or dry it for a jerky with 20 health and 15 sanity.",
  see_also = {"crockpot", "meatrack", "bonestew"} }

E "frog" { cat = "creature", see = {"frog", "froglegs"}, pri = 72,
  quip = "Ribbit. It's reaching for your wallet.",
  good = "Frog legs are half a meat each. With a vegetable they make a 20-health Froggle Bunwich.",
  bad  = "Every hit knocks an item out of your inventory. Fight four and you'll be naked.",
  tip  = "Lead one away from its pond. Let it hop, step back, hit twice.",
  more = { {"In spring", "It can rain frogs. Yes, from the sky. Get away from them, and let them find some beefalo or spiders to bother."} },
  see_also = {"pond", "spring"} }

E "mosquito" { cat = "creature", quip = "It only wants a little. It always only wants a little.",
  good = "Its sack heals 8 when used.",
  bad  = "Weak alone, but they come in clouds and they never stop.",
  tip  = "One or two hits, or a bug net. Don't sleep near marsh ponds." , see_also = {"swamp"} }

E "pond" { name = "Pond", cat = "place", see = {"pond", "pond_mos", "pond_cave"},
  quip = "Peaceful water. It's staring at you.",
  good = "Fishing works all day for free: fish are both meat AND fish in a pot. Fish Sticks heal 40.",
  bad  = "Frogs by day, mosquitoes by night if it's a marsh pond. Frozen over in winter.",
  tip  = "Fishing Rod: 2 twigs, 2 silk. Cook 1 fish, 1 twig and 2 berries for Fish Sticks.", see_also = {"fishsticks", "frog"} }

E "pigman" { name = "Pig", cat = "creature", see = {"pigman"}, pri = 74,
  quip = "He walks, he talks, he's bacon. Don't say that out loud.",
  good = "Give him any meat and he fights, chops trees and follows you for a while. Best bodyguard money can't buy.",
  bad  = "33 damage a slap if you hit one, and neighbours help. Never feed one four monster meats.",
  tip  = "Hand over a morsel or monster meat (one at a time), then walk him to your troubles.",
  more = {
    {"Friend prices", "Bigger food, longer friendship, up to 2.5 days. Jerky and pots of stew count too."},
    {"For pig skin", "Pig skin makes the Football Helmet and Ham Bat, the two best early fighting items. Pigs drop it sometimes. Spiders fighting pigs will do the job for you."},
    {"The secret", "On a full moon, or after eating too much monster meat, a pig becomes a Werepig: over 500 health and 40 damage. Stay indoors, which in your case means far away.", lock = "werepig"},
  }, see_also = {"pigking", "pighouse", "footballhat"} }

E "werepig" { name = "Werepig", cat = "creature", see = {"werepig"}, pri = 92, secret = true,
  quip = "Oh, did I forget to mention the full moon? I did. I absolutely did.",
  good = "Drops two meat and a guaranteed pig skin.",
  bad  = "525 health, 40 damage, fast, and very upset. It eats anything on the ground.",
  tip  = "Throw food on the floor: it stops to eat. Then leave, or hit it while it chews. It turns back by morning.",
  see_also = {"pigman"} }

E "pighouse" { name = "Pig House", cat = "place", see = {"pighouse", "pigskin"}, party = true, pri = 70,
  quip = "Real estate! The neighbours smell, but so do you.",
  good = "A pig village is a safe base spot for most people: guards by day, and they keep monsters busy.",
  bad  = "Pigs eat your vegetables, and a full moon makes them terrible neighbours. Webber and Wurt aren't welcome.",
  tip  = "Build a screen away, close enough to run to for help.", see_also = {"pigman", "pigking", "basespots"} }

E "merm" { cat = "creature", see = {"merm", "mermhouse", "mermhouse_crafted"}, pri = 87,
  quip = "Fishy fellow. He'd like you to leave. He's telling his brothers.",
  good = "Drops fish and frog legs, enough for several dinners.",
  bad  = "500 health and 30 damage, and hitting one brings the whole street. Not for beginners.",
  tip  = "Don't go near their huts. If they chase, run towards pigs: the two hate each other.",
  see_also = {"swamp", "pigman"} }

E "tentacle" { cat = "creature", see = {"tentacle"}, pri = 95, secret = true,
  quip = "Surprise! I did say not to stand still.",
  good = "It can drop a Tentacle Spike: 51 damage, the best weapon you can own in week one.",
  bad  = "34 damage a swing, 500 health, and there are more under the mud you haven't met.",
  tip  = "Run straight out, don't dodge. To kill one: step in, wait for it to swing, step out, two hits, repeat. Or lead merms over it.",
  more = {
    {"How to spot them", "Listen. There's a rumble before one comes up. Walk along the edge of the marsh and never stop in the middle."},
    {"Let others do it", "Tentacles hit everything. Lead spiders or merms through and collect what's left in the morning."},
  }, see_also = {"swamp", "tentaclespike"} }

E "beefalo" { cat = "creature", see = {"beefalo", "babybeefalo"}, party = true, pri = 72,
  quip = "Big, woolly, and gentle. Until its backside turns red.",
  good = "Endless manure for farms, wool from a razor at night, and a living wall when hounds come.",
  bad  = "1000 health. Hit one and the herd answers. In mating season (red behinds) they attack anyone near.",
  tip  = "Hounds coming? Stand in the herd. The hounds will bite a beefalo, and that's the end of the hounds.",
  more = {
    {"Shave, don't slay", "With a razor, shave them while they sleep: 3 wool each. 4 wool and 4 silk make a Winter Hat."},
    {"Ride one", "Put a saddle on and feed it twigs and grass daily for about 20 days and it's yours for good. A tamed one is a horse, a tank and a friend."},
    {"A great base spot", "Living beside a herd solves hounds, farming and winter hats at once. Leave some space in mating season."},
  }, see_also = {"poop", "winterhat", "hounds"} }

E "poop" { name = "Manure", see = {"poop", "guano"},
  quip = "Congratulations. You've found treasure.",
  good = "Feeds berry bushes, grass and farm soil. It also burns, if you hate your nose.",
  bad  = "It's manure. In your pocket. Next to the sandwiches.",
  tip  = "Follow a beefalo herd. Take 20, use one on each transplanted bush.", see_also = {"beefalo", "farming", "berrybush"} }

E "koalefant" { name = "Koalefant", cat = "creature", see = {"koalefant_summer", "koalefant_winter", "dirtpile", "animal_track"}, pri = 73,
  quip = "Footprints! Someone went this way. Someone large.",
  good = "At the end of the trail: 8 meat and a trunk that makes the best winter vest.",
  bad  = "1000 health, 50 damage. And now and then the tracks belong to something that was tracking you.",
  tip  = "Follow the dirt piles with a weapon in hand. Hit it in the back, keep your distance, repeat. It runs, so use trees to corner it.",
  more = { {"The other thing", "Later in the game a trail may end at a Varg or an Ewecus instead. Have armour on before you check the last pile.", lock = "warg"} },
  see_also = {"warg", "trunkvest_winter"} }

E "tallbird" { cat = "creature", see = {"tallbird", "tallbirdnest", "tallbirdegg"}, pri = 87,
  quip = "One eye, two legs, zero patience.",
  good = "Its egg is worth 4 eggs in a pot. With one vegetable it makes Tall Scotch Eggs: 60 health, 150 hunger.",
  bad  = "800 health and 50 damage, and it will chase you a long way for that egg.",
  tip  = "Steal the egg while it sleeps at night, or lure it off and run a circle. It lays again.",
  see_also = {"rockyland"} }

E "catcoon" { cat = "creature", see = {"catcoon", "catcoonden"},
  quip = "Finally, someone with taste. It dislikes you.",
  good = "Give it a little meat and it follows, then coughs up useful gifts.",
  bad  = "It steals birds and butterflies, and killing it is very naughty.",
  tip  = "Feed it, don't fight it." }

E "lightninggoat" { name = "Volt Goat", cat = "creature", pri = 74,
  quip = "Do not pet. Do not pet. You're going to pet it.",
  good = "Its horn makes a Morning Star, brilliant in the rain. When charged it gives electric milk.",
  bad  = "700 health and the herd joins in. Charged ones shock you when you hit them.",
  tip  = "Corner one against walls or rocks. Never fight right after lightning.", see_also = {"desert"} }

E "buzzard" { cat = "creature", quip = "Patient. Polite. Waiting for you to finish dying.",
  good = "Drops a drumstick, and leaves you alone if you leave the food.",
  bad  = "They steal meat you leave on the ground.",
  tip  = "Don't drop meat in the desert. Fight one with your back to nothing." }

E "hound" { cat = "creature", see = {"hound", "houndstooth"}, pri = 93,
  quip = "Who's a good boy? Not this one.",
  good = "Teeth for tooth traps, and sometimes monster meat.",
  bad  = "They hunt YOU, in packs, every few days, more each time.",
  tip  = "Fight one at a time: when it lunges, step back, then hit twice. Better still, stand among beefalo or pigs.",
  more = {
    {"The schedule", "The first pack comes between about day 5 and day 8. After that, every 5 to 12 days. Until day 10 it's 1 or 2, then 2 to 4, and after day 25 up to 6."},
    {"The warning", "Growling, and your character says something. You have between 30 seconds and 2 minutes. Stop working, put armour on, go to your defences."},
    {"Seasonal breeds", "Red ones burst into fire when they die (summer): don't fight them at base. Blue ones freeze you (winter)."},
    {"Set and forget", "10 tooth traps in a cluster kill a whole early wave. Stand behind them."},
  }, see_also = {"hounds", "trap_teeth", "beefalo"} }

E "firehound" { name = "Red Hound", cat = "creature", pri = 93,
  quip = "Same dog, but on fire. An improvement, artistically.",
  good = "Sometimes drops a red gem, for the amulet that brings you back to life.",
  bad  = "It sets fire to whatever is around it when it dies. Your base, for example.",
  tip  = "Lead it away from anything that burns before you kill it.", see_also = {"hound", "amulet"} }

E "icehound" { name = "Blue Hound", cat = "creature", pri = 93,
  quip = "Cold nose. Cold everything.",
  good = "Sometimes drops a blue gem, for the staff that freezes enemies.",
  bad  = "Its death freezes anyone standing close, while its friends keep biting.",
  tip  = "Kill it, then step away at once.", see_also = {"hound"} }

E "houndmound" { name = "Hound Mound", cat = "place", see = {"houndmound"}, pri = 85, party = true,
  quip = "Kennels! They don't close.",
  good = "Bones and teeth lie all around it.",
  bad  = "It keeps making hounds as long as it stands. There are usually several mounds.",
  tip  = "Mark it and avoid it. Never build within two screens.", see_also = {"hound", "desert"} }

E "penguin" { name = "Pengull", cat = "creature", quip = "Formal wear. At last, some standards.",
  good = "They lay eggs on the ice, free to take if you're quick.",
  bad  = "Touch one and the entire colony comes. They dress nicely and fight dirty.",
  tip  = "Pick up the eggs at the edge and keep walking.", see_also = {"winter"} }

E "walrus" { name = "MacTusk", cat = "creature", see = {"walrus", "little_walrus", "walrus_camp"}, pri = 90, party = true,
  quip = "The hunter, his boy and his dogs. You're the picnic.",
  good = "Can drop a Walrus Tusk for the Walking Cane (25% faster, forever) and a hat with superb sanity.",
  bad  = "He shoots darts for 33 from a distance and runs away when you come close.",
  tip  = "Kill the two blue hounds first. Then rush him and corner him, or strike as he pauses to shoot. He returns to his camp every few days all winter.",
  see_also = {"cane", "winter"} }

E "krampus" { cat = "creature", pri = 94, secret = true,
  quip = "He's from accounts. It's about the butterflies.",
  good = "There's a tiny chance of the Krampus Sack, the largest backpack in the game.",
  bad  = "He grabs everything he can carry, from the floor and your chests, and hops into his sack.",
  tip  = "Kill him quickly: 300 health. He only cares about stealing, so hit from behind.",
  more = { {"Why he came", "Innocent deaths add up: butterflies, birds and rabbits count a little, pigs 3, beefalo 4, catcoons 5 and a poor Glommer 50. Around 30 to 50 points in a short time and he visits. It fades if you behave."} } }

E "ghost" { cat = "creature", pri = 89, quip = "Awkward. You two haven't met properly.",
  good = "Slow. Very slow. You can stroll away from it.",
  bad  = "Hurts whenever it's near, and being near drains sanity too.",
  tip  = "Walk away. It gives up. It's not worth a fight.", see_also = {"gravestone"} }

E "bunnyman" { name = "Bunnyman", cat = "creature", see = {"bunnyman", "rabbithouse"}, pri = 80, party = true,
  quip = "He's lovely. He's a vegetarian. Empty your pockets. Now.",
  good = "Give him a carrot and he fights for you: 200 health, 40 damage. Great cave neighbours.",
  bad  = "If you carry any meat at all, he attacks on sight.",
  tip  = "Before visiting, drop every bit of meat, including jerky and frog legs. Then hand out carrots.",
  see_also = {"caves", "carrot"} }

E "bat" { name = "Batilisk", cat = "creature", see = {"bat", "batcave", "batwing"}, pri = 87,
  quip = "Flapping. Screeching. My old roommate.",
  good = "Wings are half a meat each. Two hits with a good weapon and it's down.",
  bad  = "They pour out of sinkholes at dusk, and they come in threes.",
  tip  = "Don't camp near a sinkhole. Fight them one lunge at a time.", see_also = {"cave_entrance"} }

E "slurtle" { name = "Slurtle", cat = "creature", see = {"slurtle", "snurtle", "slurtlehole"}, pri = 70,
  quip = "Slow, sticky, explosive. We've all had days like that.",
  good = "Slurtle slime explodes, and the shell can become a helmet that blocks 90%.",
  bad  = "They eat any stone or mineral on the floor, and 1200 health is a lot of hitting.",
  tip  = "Drop a rock and they come over to eat. That's when you attack.", see_also = {"caves"} }

E "rocky" { name = "Rock Lobster", cat = "creature", pri = 72, quip = "Built like a boulder. Thinks like one too.",
  good = "Feed it rocks and it becomes your slow, almost unkillable friend: 2250 health, still growing.",
  bad  = "Hits for over 50, and its shell shrugs off most weapons.",
  tip  = "Give it a few flint or rocks. Don't hit it.", see_also = {"caves"} }

E "monkeybarrel" { name = "Splumonkeys", cat = "creature", see = {"monkey", "monkeybarrel"}, pri = 80,
  quip = "They throw things. You'll recognise the smell.",
  good = "Bananas, and barrels full of stolen odds and ends.",
  bad  = "They pick up everything you drop, and during a nightmare they turn savage.",
  tip  = "Throw them a banana, take what you came for and don't stop.", see_also = {"ruins"} }

E "slurper" { cat = "creature", pri = 88, quip = "A hat that eats you. Fashion has a price.",
  good = "Its pelt makes a belt that slows hunger a lot.",
  bad  = "It jumps on your head and drains hunger while you flail about in the dark.",
  tip  = "Wear a helmet: it can't sit on an occupied head.", see_also = {"ruins"} }

E "worm" { name = "Depths Worm", cat = "creature", pri = 95, secret = true,
  quip = "Remember the pretty light? This is the pretty light.",
  good = "Drops a true Glow Berry and a lot of monster meat.",
  bad  = "900 health and 75 damage a bite. In the caves they also come for you the way hounds do above.",
  tip  = "It lunges from the ground. Step back, wait for the miss, hit two or three times, step back.", see_also = {"wormlight_plant", "caves"} }

E "cavespiders" { name = "Cave Spiders", cat = "creature", see = {"spider_dropper", "spider_hider", "spider_spitter", "spiderhole", "dropperweb"}, pri = 88,
  quip = "Look up. No, sorry. Too late.",
  good = "Plenty of silk and glands.",
  bad  = "Danglers drop on you from the ceiling, Spitters shoot, and the shelled ones shrug off damage.",
  tip  = "White web on the cave floor means one is above. Walk round it.", see_also = {"spider", "caves"} }

E "lureplant" { cat = "creature", see = {"lureplant", "lureplantbulb"}, pri = 80,
  quip = "Free meat on a plant! What could possibly be growing around it?",
  good = "Leafy meat for the pot, and a bulb you can plant to guard a place.",
  bad  = "It appears near your things and swallows whatever is on the ground. Its garden has teeth.",
  tip  = "Take the meat from the middle at arm's length, or kill the bulb with ranged attacks. In winter it sleeps, so remove it then.",
  see_also = {"lureplantfarm"} }

E "glommer" { cat = "creature", see = {"glommer", "statueglommer", "glommerflower"}, party = true, pri = 71,
  quip = "Fat, fluffy, harmless, adored by all. I can't stand him.",
  good = "A pet that lifts sanity and drops goop, which is rich fertilizer and heals 40.",
  bad  = "Hurt him and it's the naughtiest thing you can do. Somebody will come about it the same hour.",
  tip  = "Visit the statue on a full moon and pick the flower. Whoever carries it is followed by Glommer.",
  see_also = {"fullmoon"} }

E "chester" { cat = "creature", see = {"chester", "chester_eyebone"}, party = true, pri = 76,
  quip = "A box that loves you. That makes one of us.",
  good = "Nine extra slots that follow you anywhere. Carry the Eye Bone and he comes.",
  bad  = "He has 450 health and no sense. He also comes to boss fights. He grows back, his contents land on the floor.",
  tip  = "Pick up the Eye Bone and keep it. Put it down far away before a dangerous fight.",
  more = { {"The upgrades", "On a full moon, fill all 9 slots: blue gems make a Snow Chester that keeps food cold, and nightmare fuel makes a Shadow Chester with 12 slots."} },
  see_also = {"backpack"} }

E "hutch" { cat = "creature", see = {"hutch", "hutch_fishbowl"}, party = true, pri = 74,
  quip = "Chester's cousin from the bad side of the ground.",
  good = "Nine moving slots underground, and with a light source inside he glows.",
  bad  = "He won't leave the caves with you.",
  tip  = "Carry the Star-Sky and he follows. Put a light source inside him and he lights your way.", see_also = {"caves"} }

E "carrat" { cat = "creature", quip = "That carrot has feet. Continue as normal.",
  good = "Catch it in a trap: it's a carrot in every way that matters.",
  bad  = "It runs. You knew that.", tip = "Trap it, don't chase it.", see_also = {"moonisland"} }

E "gestalt" { name = "Gestalt", cat = "creature", see = {"gestalt", "gestalt_guard"}, pri = 86,
  quip = "They only want to share their thoughts. All of them. At once.",
  good = "On the moon's ground, high sanity turns into 'enlightenment', and that has uses.",
  bad  = "When your mind is too calm up here, they fly at you and knock you out cold.",
  tip  = "On the lunar island, being a little low on sanity is the safe state. Dodge sideways when they swoop.",
  see_also = {"moonisland", "sanity"} }

E "fruitdragon" { name = "Saladmander", cat = "creature", quip = "A dragon you can put in a salad. Try both.",
  good = "Drops a dragon fruit, the heart of Dragonpie.",
  bad  = "900 health, and when ripe it breathes a little fire.",
  tip  = "Fight one that isn't glowing yet.", see_also = {"moonisland"} }

E "chess" { name = "Clockwork Chessmen", cat = "creature", see = {"knight", "bishop", "rook"}, pri = 91, party = true,
  quip = "My old set. They still play. They still cheat.",
  good = "Each drops gears: 1 for an Icebox, 2 for the machine that stops summer fires.",
  bad  = "900 health apiece. Bishops shoot for 40, rooks charge through walls. They guard good things.",
  tip  = "Wake one at a time. Knight: step back from the kick, hit twice. Bishop: circle close behind it. Rook: sidestep, let it hit a rock.",
  see_also = {"gears", "icebox"} }

E "gears" { quip = "Its heart. Still ticking. Lovely.",
  good = "1 plus 2 gold and a cut stone is an Icebox, the biggest upgrade your food will ever get.",
  bad  = "Rare at first. Don't spend your first one on anything but the Icebox.",
  tip  = "More come from tumbleweeds, graves and the clockwork things. WX-78 can even eat them.", see_also = {"icebox", "chess"} }

E "nightmarecreature" { name = "Shadow Creatures", cat = "creature", see = {"crawlinghorror", "terrorbeak", "crawlingnightmare", "nightmarebeak", "oceanhorror"}, pri = 96,
  quip = "Oh good, you can see them now. They could always see you.",
  good = "Each drops Nightmare Fuel. Experts go mad on purpose for this.",
  bad  = "They are as real as you believe, and you believe a lot. A Terrorbeak hits for 50.",
  tip  = "Get your sanity up: cooked green caps, jerky, sleep, Garland. They fade once you calm down. To fight, step back from the bite and hit twice.",
  see_also = {"sanity", "nightmarefuel"} }

E "nightmarefuel" { name = "Nightmare Fuel", quip = "Bottled panic. Vintage.",
  good = "The base of magic: Dark Sword (68 damage), Night Armour, life-giving amulets.",
  bad  = "Most of what it makes slowly eats your sanity.",
  tip  = "First use: a Life Giving Amulet (2 fuel, 3 gold, 1 red gem). Death becomes an inconvenience.", see_also = {"amulet", "nightmarecreature"} }

end
