return function(E)

E "crockpot" { name = "Crock Pot", cat = "food", see = {"cookpot"}, pri = 66, party = true,
  quip = "A pot. Four ingredients. Endless ways to disappoint yourself.",
  good = "Turns scraps into real meals. One morsel and three berries become 62.5 hunger.",
  bad  = "Two monster meats, or too much junk, and you get something that hurts to eat.",
  tip  = "Four slots. One slot decides the dish, the rest is filler. Best fillers: berries, ice, mushrooms, carrots.",
  more = {
    {"The five to learn first", "Meatballs: any meat + 3 filler (62 hunger). Butter Muffin: butterfly wings + vegetable + 2 filler (20 health). Fish Sticks: fish + twig + 2 filler (40 health). Pierogi: meat + egg + vegetable + 1 filler (40 health). Honey Ham: 2 meat + honey + 1 filler (30 health, 75 hunger)."},
    {"Rules that never change", "Never two monster meats. Twigs only when a recipe wants them, and only one. Four pieces of anything raw is nearly always a waste."},
    {"Batch cooking", "Finished food keeps in the pot for a while. Leave a cooked pot closed until you're hungry."},
    {"Everyone's pots", "Build two or three. A group eats four times a day, and waiting for a pot is how fights start."},
  }, see_also = {"meatballs", "perogies", "icebox", "faq_heal"} }

E "meatballs" { cat = "food", quip = "Don't ask what's in them. You put it there. You KNOW what's in them.",
  good = "62.5 hunger from one bit of any meat. Nothing else gives this much for so little.",
  bad  = "Only 3 health. It keeps you fed, it doesn't patch you up.",
  tip  = "1 meat of any kind (a morsel or a frog leg is enough) and 3 filler. Not twigs.", see_also = {"crockpot", "perogies"} }

E "bonestew" { name = "Meaty Stew", cat = "food", quip = "A whole farm in a bowl.",
  good = "150 hunger. One bowl is two full days.",
  bad  = "Costs 3 full meats, and eating it half-full wastes most of it.",
  tip  = "3 meat and 1 filler. Eat only when you're nearly empty.", see_also = {"meatballs"} }

E "perogies" { name = "Pierogi", cat = "food", quip = "Little pillows of not dying.",
  good = "40 health and 37.5 hunger, and they stay good for 20 days. The healing food experts carry into boss fights.",
  bad  = "You need a steady egg supply, which means a bird in a cage.",
  tip  = "1 meat, 1 egg, 1 vegetable, 1 filler (not a twig). One monster meat as the meat is fine.",
  more = { {"The endless supply", "Feed the caged bird cooked monster meat: that's the egg. Another monster meat in the pot, any mushroom or carrot, and a berry. The entire dish came from things you didn't want."} },
  see_also = {"birdcage", "monstermeat", "healing"} }

E "fishsticks" { name = "Fish Sticks", cat = "food", quip = "Fish, on a stick. A chef of rare ambition.",
  good = "40 health and 37.5 hunger for a single fish.",
  bad  = "Spoils in 10 days, and ponds freeze in winter.",
  tip  = "1 fish, exactly 1 twig, 2 filler.", see_also = {"pond", "healing"} }

E "honeyham" { name = "Honey Ham", cat = "food", quip = "Now you're showing off.",
  good = "30 health and 75 hunger in one dish: healing and dinner together.",
  bad  = "Needs a honey supply. That means bees, and bees mean manners.",
  tip  = "1 honey and more than 1.5 meat (say, a meat and a morsel or two), no twigs. With less meat you get Honey Nuggets instead.", see_also = {"beebox", "honey"} }

E "baconeggs" { name = "Bacon and Eggs", cat = "food", quip = "The breakfast of people who still have hope.",
  good = "75 hunger, 20 health, and it keeps for 20 days.",
  bad  = "Uses 2 eggs and more than one meat.", tip = "2 eggs, 1 meat, 1 morsel. No vegetables.", see_also = {"birdcage"} }

E "butterflymuffin" { name = "Butter Muffin", cat = "food", quip = "You monster. Is there any left?",
  good = "20 health and 37.5 hunger with no meat involved.",
  bad  = "Somebody had to pull the wings off.",
  tip  = "1 butterfly wings, 1 vegetable (or 1 mushroom) and 2 filler. No meat.", see_also = {"butterfly"} }

E "ratatouille" { cat = "food", quip = "It's vegetables. It tastes of vegetables. Next.",
  good = "Any vegetable in the pot with no meat makes this. It uses up what's going soft.",
  bad  = "25 hunger and 3 health: barely better than eating the carrots.",
  tip  = "Swap one vegetable for any scrap of meat and you'd have Meatballs, at more than double.", see_also = {"meatballs"} }

E "honeynuggets" { name = "Honey Nuggets", cat = "food", quip = "Small, golden, gone.",
  good = "20 health and 37.5 hunger for one small meat and one honey.",
  bad  = "Add more meat and you'd have Honey Ham for twice the hunger.", tip = "1 honey, up to 1.5 meat, filler. No twigs.", see_also = {"honeyham"} }

E "dragonpie" { cat = "food", quip = "No dragons were harmed. Just one very confused fruit.",
  good = "40 health and 75 hunger with no meat. One of the best dishes in the game.",
  bad  = "Dragon fruit only grows well in spring and summer, and it drains the soil.",
  tip  = "1 dragon fruit and 3 filler that isn't meat. Berries or ice work.", see_also = {"farming"} }

E "trailmix" { name = "Trail Mix", cat = "food", quip = "For people who say 'let's just walk there'.",
  good = "30 health, 15 days on the shelf, no meat.",
  bad  = "Only 12.5 hunger.", tip = "Birchnut, berry, another fruit or nut, and filler. No meat, eggs, vegetables or dairy.", see_also = {"deciduoustree"} }

E "monsterlasagna" { name = "Monster Lasagna", cat = "food", quip = "You used two, didn't you. I told you one.",
  good = "Animals and Webber will eat it.",
  bad  = "Minus 20 health and minus 20 sanity.",
  tip  = "It happens when a pot holds 2 or more monster things. Use one, and fill the rest with berries or ice.", see_also = {"monstermeat", "crockpot"} }

E "wetgoop" { name = "Wet Goop", cat = "food", quip = "Bravo. You invented mud.",
  good = "Nothing. It teaches humility.", bad = "Zero hunger, zero health, four ingredients gone.",
  tip  = "Too many twigs, or nothing edible to hold it together. One twig at most.", see_also = {"crockpot"} }

E "turkeydinner" { name = "Turkey Dinner", cat = "food", quip = "The Gobbler sends its regards.",
  good = "75 hunger and 20 health.", bad = "Spoils in 6 days.", tip = "2 drumsticks, 1 other meat, 1 vegetable or fruit.", see_also = {"perd"} }

E "waffles" { cat = "food", quip = "Hoarding butter? Finally, a worthy vice.",
  good = "60 health in one breakfast.", bad = "Butter is a rare drop from butterflies.", tip = "Butter, egg, berries, 1 filler.", see_also = {"butterfly"} }

E "icecream" { name = "Ice Cream", cat = "food", quip = "I scream. You scream. That last one was real.",
  good = "50 sanity in one go, and it cools you down.", bad = "Gone in 3 days, and it needs milk or butter.", tip = "Ice, something dairy, honey, 1 more ice or honey.", see_also = {"sanity"} }

E "taffy" { cat = "food", quip = "Your teeth will go before your mind does.",
  good = "15 sanity from honey alone.", bad = "Takes 3 health.", tip = "3 honey and any filler that isn't meat.", see_also = {"honey"} }

E "surfnturf" { name = "Surf 'n' Turf", cat = "food", quip = "Eating well, are we? How long have you BEEN here?",
  good = "60 health and 33 sanity together. Superb before a boss.", bad = "Takes 2.5 meat and 1.5 fish.", tip = "2 fish meat and 2 meat works. No ice.", see_also = {"healing"} }

E "jerky" { name = "Jerky", cat = "food", see = {"meat_dried", "smallmeat_dried", "monstermeat_dried"},
  quip = "Meat with patience. Something you lack.",
  good = "20 health, 25 hunger AND 15 sanity from one meat. Keeps for 20 days. The perfect travel food.",
  bad  = "Drying takes time and only works while it isn't raining.",
  tip  = "Always carry 5. Small jerky gives 8 health and 10 sanity.", see_also = {"meatrack", "healing", "sanity"} }

E "eggs" { name = "Eggs", cat = "food", see = {"bird_egg"}, quip = "Breakfast or a bird. Your call.",
  good = "The key to Pierogi (40 health) and Bacon and Eggs (75 hunger).", bad = "Alone, an egg is a sad 9 hunger.",
  tip  = "Get them endlessly: any cooked meat to a caged bird.", see_also = {"birdcage", "perogies"} }

E "fish" { name = "Fish", cat = "food", see = {"pondfish", "fishmeat", "fishmeat_small", "eel", "pondeel"}, quip = "It's looking at you. They all look at you.",
  good = "Counts as meat and fish at once. Fish Sticks turn one into 40 health.", bad = "Goes off in 3 days, sooner than any meat.",
  tip  = "Cook it the day you catch it: 1 fish, 1 twig, 2 filler.", see_also = {"fishsticks", "pond"} }

E "cropveg" { name = "Farm Crops", cat = "food", see = {"corn", "potato", "tomato", "onion", "garlic", "pepper", "asparagus", "eggplant", "pumpkin", "watermelon", "pomegranate", "durian", "dragonfruit"},
  quip = "You grew that? On purpose? I'm almost proud.",
  good = "Any vegetable works in healing dishes like Pierogi. Cooked eggplant, potato, tomato and dragon fruit heal 20 by themselves.",
  bad  = "Raw pepper takes 20 health. Raw onion and garlic take sanity. Durian counts as monster food.",
  tip  = "Give one to a caged bird to get seeds back and plant more of the best one.", see_also = {"farming", "birdcage", "perogies"} }

E "spoiled_food" { name = "Rot", cat = "food", see = {"spoiled_food", "rottenegg"}, quip = "You had one job, and it was lunch.",
  good = "Decent fertilizer, and a rotten egg goes into gunpowder.", bad = "Eating it hurts and makes you hungrier.",
  tip  = "Use it on berry bushes and farm soil. An Icebox makes food last twice as long.", see_also = {"icebox", "farming"} }

E "glowberry" { name = "Glow Berry", cat = "food", see = {"wormlight"}, quip = "Eat the light. Become the light. Regret the light.",
  good = "You shine for most of a night. Both hands stay free.", bad = "Costs 10 sanity.", tip = "Save it for a cave boss or an emergency when your torch dies.", see_also = {"worm", "lightsources"} }

end
