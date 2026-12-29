-- Longer reference pages. Listed in the book, linked from tips, never popping up by themselves.
return function(E)
local function H(id) return function(t) t.cat = t.cat or "handbook"; t.see = {}; t.book = true; E(id)(t) end end

H "healing" { title = "Healing, ranked",
  quip = "Everything that puts blood back in.", good = "The best healing is not getting hit: armour first.", bad = "Raw meat, red caps and monster food do the opposite.",
  tip = "Keep two kinds on you: something that doesn't rot (salve, poultice) and something strong (Pierogi).",
  more = { {"On the spot", "Butterfly wings 8. Spider gland 8. Mosquito sack 8. Healing Salve 20. Raw blue cap 20 (minus 15 sanity). Honey Poultice 30."},
           {"From the pot", "Butter Muffin, Froggle Bunwich, Honey Nuggets 20. Honey Ham, Trail Mix 30. Pierogi, Fish Sticks, Dragonpie, Flower Salad 40. Waffles, Surf 'n' Turf, Tall Scotch Eggs 60. Mandrake Soup 100. Jellybeans 122 over time."},
           {"While you wait", "Sleeping in a tent: all night long, at the price of hunger. Siesta Lean-to by day in summer."},
           {"When dead", "Telltale Heart, Meat Effigy, Touch Stone, Life Giving Amulet."} } }
H "kiting" { title = "Kiting: how to never get hit",
  quip = "Dancing. With consequences.", good = "Works on nearly every enemy, giants included.", bad = "Doesn't work on crowds, or while you're slowed by webs, marble or cold.",
  tip = "Walk in, it swings, walk out, it misses, hit 2 or 3 times, walk out.",
  more = { {"Practise in this order", "One spider (hits after a lunge, 2 free hits). One hound (lunges, 2 hits). A pig (2 hits). A tentacle (2 hits). Then the winter giant (3 hits)."},
           {"What helps", "A Walking Cane between swings, a path under your feet, hunger above zero, an empty field."},
           {"Hold on to F", "F attacks the nearest hostile thing. Ctrl+F also hits peaceful ones."} } }
H "lightsources" { title = "Light, ranked", quip = "Anything but the dark.", good = "Any of these keeps Charlie away.", bad = "Every light runs out. Have the next one ready.",
  tip = "Early: Fire Pit at home, torch on the road. Later: a lantern.",
  more = { {"Quick", "Torch: 75 seconds, 2 grass 2 twigs. Campfire: a whole night with logs, 3 grass 2 logs."}, {"Lasting", "Lantern and Miner Hat: over a night on a full charge, refilled with light bulbs. Fireflies planted around a base glow every night for free."}, {"Odd ones", "Glow Berry: your own body shines. Full moon: no light needed at all. Burning tree: beautiful, brief, regrettable."} } }
H "basespots" { title = "Where to live", quip = "I've seen a thousand bases burn. Here's what the rest did right.", good = "Good spots have food, wood and guards close by.", bad = "No spot has everything. Choose what you hate walking for.",
  tip = "Mark candidates in the first four days and settle by day 7.",
  more = { {"By the Pig King", "Gold for meat, a village of guards, usually birchnut forest. Watch out on full moons. Not for Webber or Wurt."},
           {"Savanna and beefalo", "Rabbits, grass, manure, wool and a wall against hounds. Best for beginners. Take care in mating season."},
           {"Crossroads", "Several paths meeting: everything is one quick run away. Good for groups."},
           {"Swamp edge", "Only for Wurt, or a Wickerbottom who wants reeds."},
           {"Oasis", "For your second year: summer fish, no sandstorm."} } }
H "maphelp" { title = "Finding your way", quip = "You are here. That's the bad news.", good = "The map remembers everything you've walked past.", bad = "It doesn't show what's moving.",
  tip = "Press M. Walk along the coast first, then follow the paths inward.",
  more = { {"What to look for", "Pig King, savanna with beefalo, swamp, rocky land, a sinkhole, a Touch Stone, wormholes. When you've got these seven, you know your world."},
           {"Lookout Towers", "Climb one and fly the camera: it fills in the map. Two towers found means instant travel."} } }
H "farming" { title = "Farm layouts", quip = "Plants have friends and enemies. They're more social than you.",
  good = "The right three crops together feed each other: no fertilizer, ever.", bad = "Alone, or out of season, crops stay small and need constant attention.",
  tip = "Build a plot with a Garden Digamajig (3 boards, 2 rope, 2 flint). Plant with 4 or more of each crop, close together. Water. Remove weeds.",
  more = {
   {"How it works", "Each crop takes one or two of three foods from the soil (growth formula, compost, manure) and gives back the others. Three crops that need different foods keep the soil full."},
   {"Autumn", "Potato + carrot + corn, equal numbers. Or pumpkin + eggplant + corn. Potatoes are the best beginner crop: cooked, 25 hunger and 20 health each."},
   {"Winter", "Carrot + asparagus + potato. Few things grow, so plant the last batch on day 20."},
   {"Spring", "Onion + garlic + dragon fruit. Everything grows quicker, and rain waters it for you."},
   {"Summer", "Onion + garlic + pepper, or pomegranate + garlic + dragon fruit. Water twice a day."},
   {"Giant crops", "If a crop is never thirsty, hungry, crowded, lonely or out of season, it grows giant and gives far more. Talk to your plants. Yes, really. It counts."},
   {"The bird trick", "Give a crop to a caged bird and you get seeds of that crop back. Start with random seeds, then choose your favourites."},
  } }
H "loops" { title = "Farms that run themselves", quip = "Work once, eat forever, get fat, get slow, get eaten.",
  good = "Three loops running and you never look for food again.", bad = "Each takes an afternoon to build and a visit every few days.", tip = "Build the bird loop first.",
  more = { {"The bird loop", "Spiders or hounds drop monster meat. Cook it, give it to a caged bird, get an egg. Egg + monster meat + vegetable + berry: Pierogi. Everything in it was rubbish."},
           {"The bee loop", "4 bee boxes in a square, 12 or more flowers around. Honey every few days for ham, poultices and taffy. Harvest in winter or at dusk."},
           {"The spider corner", "A den ringed by tooth traps, with a path in for you. Walk by at dusk, collect at dawn: silk, glands, meat."},
           {"The rabbit row", "8 traps on 8 holes. Check at noon and at dusk."},
           {"The beefalo pen", "Walls around part of a herd: manure for farms, wool for hats, and a safe place for hounds to regret their choices."} } }
H "lureplantfarm" { title = "The lureplant trick", quip = "Teaching a carnivore to work for you.", good = "Its plants catch passing creatures and store what they drop. On a rock floor it grows nothing at all.", bad = "Planted near your base it eats your base.",
  tip = "Plant the bulb far from home on a path where rabbits, spiders or birds pass. Kill it with darts when it's full." }

-- Pearl ------------------------------------------------------------------------
H "pearl" { title = "Pearl's list", tracker = "pearl", party = false, quip = "A lonely old crab with a broken house. Be nice. For once I mean it.",
  good = "Do her favours and she sells rare things, and at the end gives you something the Crab King wants back.",
  bad  = "Her island is a boat trip away, and she's picky.",
  tip  = "Best order: repair the house first (it needs the most materials), then do the easy ones: flowers, driftwood, drying racks.",
  more = {
    {"Packing for the first trip", "10 boards, 10 flowers' worth of butterflies, 1 fireflies, 6 bushes or saplings with manure, 18 pieces of meat for her racks, an umbrella."},
    {"House, part 1", "10 cookie cutter shells, 10 boards, 1 fireflies."}, {"House, part 2", "10 marble, 5 cut stone, 3 light bulbs."}, {"House, part 3", "10 moon rock, 5 rope, 5 carpeted flooring."},
    {"Her garden", "10 flowers near the house (release butterflies there). 8 bushes or plants that can be picked. Remove the lureplant if one grows."},
    {"Her shore", "Clear the sunken junk around the island with a pinchin' winch. Fill every drying rack with meat."},
    {"Fish", "A heavy fish (about 70% of its maximum weight). And one special fish of each season, brought alive."},
    {"By weather", "Rain: give her an umbrella. Snow: a Puffy Vest. Summer: a Flower Salad."},
    {"Last", "Build her a chair (needs a sawhorse for carpentry)."},
    {"Her shop", "Opens at friendship level 1 and grows at 3, 6, 8 and 9. At level 10 with the house complete she gives you her pearl."},
  } }
end
