-- The pull-up FAQ: five categories, each a list of questions. Answers are long on purpose.
-- These never pop up. They are only in the book.
return {

{ id = "faq_dying", title = "How do I stop dying?", quip = "Oh, now you're asking.", items = {
  {"What kills beginners?", "In order: the dark, hounds, spiders, hunger, tentacles, the first winter. All six are avoidable: carry torch materials, wear armour, fight one thing at a time, cook meat with filler, never stop in the swamp, make a Thermal Stone."},
  {"How do I survive the night?", "Light. A campfire is 3 grass and 2 logs, a torch is 2 grass and 2 twigs. Neither needs science. Total darkness kills in two hits. If you hear a sound in the dark, you have seconds."},
  {"How do I fight without getting hurt?", "Kiting. Everything winds up before it hits. Walk in to make it swing, step back so it misses, then hit two or three times and step back again. Practise on one spider in daylight. Hold F to attack the nearest enemy."},
  {"What armour should I wear?", "Football Helmet (1 pig skin, 1 rope) and a backpack for daily life. Log Suit (8 logs, 2 rope) and the helmet for real fights: a suit alone stops 80% of the damage. Armour saves more health than any food gives back."},
  {"Hounds are coming, what now?", "You hear growls between 30 seconds and 2 minutes ahead. Go and stand in a beefalo herd or beside pigs, or behind 10 tooth traps. Never fight at the base in summer: the red ones set fires."},
  {"How do I survive winter?", "Before day 21: Winter Hat (4 beefalo wool, 4 silk), 2 Thermal Stones (10 rocks, 1 pickaxe, 3 flint), 10 dried meat, a chest of grass and twigs. Heat the stone by the fire, go out, come back before it turns blue."},
  {"How do I survive summer?", "An Ice Flingomatic (2 gears, 15 ice, 2 electrical doodads) stops fires at home. Chill a Thermal Stone in the Icebox and carry an umbrella. Or move into the caves for 15 days. Plenty of experts do."},
  {"I died. Now what?", "Find a Touch Stone (a stone ring with pig heads), a Meat Effigy, or a friend with a Telltale Heart (3 grass, 1 spider gland). Your things are where you fell. Each revival by a friend lowers your maximum health: Booster Shots give it back."},
  {"My sanity is low and things are weird.", "Pick flowers (+5), wear a Garland, eat cooked green caps, jerky or taffy (+15 each), or sleep in a tent. Below about 15% the shadows are real and bite."},
}},

{ id = "faq_heal", title = "How do I heal and eat?", quip = "In that order, if you please.", items = {
  {"What heals me right now?", "Butterfly wings 8. Spider gland 8. Raw blue cap 20 (costs 15 sanity). Healing Salve 20 (2 ash, 1 rock, 1 gland). Honey Poultice 30 (1 papyrus, 2 honey). Jerky 20. Pierogi and Fish Sticks 40."},
  {"What's the best healing over time?", "Sleeping. A tent (6 silk, 4 twigs, 3 rope) gives back most of your health and sanity in one night and costs hunger, so go to bed fed."},
  {"What do I eat in the first days?", "Berries, carrots and cooked morsels from rabbits. Put 4 traps on rabbit holes. By day 5 have a crock pot: 3 cut stone, 6 charcoal, 6 twigs."},
  {"Which crock pot dishes should I learn?", "Meatballs: 1 meat, 3 filler. Pierogi: 1 meat, 1 egg, 1 vegetable, 1 filler. Fish Sticks: 1 fish, 1 twig, 2 filler. Honey Ham: 2 meat, 1 honey, 1 filler. Meaty Stew: 3 meat, 1 filler. Butter Muffin: butterfly wings, 1 vegetable, 2 filler. That's a full menu for a year."},
  {"What is filler?", "Something harmless to fill the pot: berries, ice, mushrooms, carrots. Not twigs, unless the recipe says so. Not a second monster meat, ever."},
  {"Can I use monster meat?", "Yes: exactly one per pot, with better food around it. Two make Monster Lasagna, which hurts. Extra monster meat goes to a caged bird: cooked, each becomes an egg."},
  {"How do I feed people forever?", "Birdcage (eggs from monster meat), 6 drying racks, 4 bee boxes, 8 rabbit traps, and a farm with potatoes, or whatever suits the season. Any two of these feed one person."},
  {"Food keeps rotting!", "Icebox: 2 gold, 1 gear, 1 cut stone. Food lasts twice as long. Jerky, Pierogi and honey last weeks even without one."},
  {"How do I get sanity from food?", "Cooked green cap, cooked cactus, jerky and taffy give 15. Small jerky and dried kelp give 10. Surf 'n' Turf gives 33 and 60 health with it. Ice Cream gives 50."},
}},

{ id = "faq_now", title = "What should I do now?", quip = "Panic is an option. Not the best one.", timeline = true, items = {
  {"Day 1", "Collect 20 twigs, 20 grass, 4 flint, flowers and any food. Make an axe and a pickaxe. Chop 10 logs. Follow a path. Campfire at dusk. 12 petals: Garland."},
  {"Days 2 to 4", "Look for gold, rocks, rabbits, and pigs or beefalo. Build a Science Machine wherever you stand: craft a backpack, a spear, rope and a Log Suit. Get 6 charcoal by burning a few trees."},
  {"Days 5 to 8", "Pick a home (see 'Where do I live?'). Fire Pit, crock pot, chest. Armour on by day 5: the first hounds come about now. Find the swamp and take reeds in daylight."},
  {"Days 9 to 14", "Alchemy Engine. Bird Trap and Birdcage. 4 to 6 drying racks. Move grass, saplings and berry bushes home with a shovel. Shave sleeping beefalo."},
  {"Days 15 to 20", "Winter Hat, 2 Thermal Stones, 10 jerky, 40 grass, 40 twigs, 40 logs. Ice Box if you found a gear. Heal up."},
  {"Winter (days 21 to 35)", "Short trips. Hunt a koalefant and MacTusk (his tusk is a Walking Cane). Around day 30 you'll hear a giant: go outside your base and wait. Bring Log Suit, helmet, weapon and 5 healing foods."},
  {"Spring (days 36 to 55)", "Rain gear and a Lightning Rod. Biggest harvests of the year. Tame a beefalo before mating season, or stay away from the herd until it's over."},
  {"Summer (days 56 to 70)", "Flingomatic running and a cold stone in the bag. Or take the group into the caves for ruins, gems and Thulecite."},
  {"I'm safe and bored. What are the big goals?", "Ride: tame a beefalo (about 20 days of feeding). Sail: build a boat, find the moon's island and Pearl. Dig: caves, ruins and the horned guardian. Hunt: every giant once. Finish: mend the broken marble statues (the shadow road) or gather the altars on the moon's island (the light road). Each road ends in the hardest fight there is."},
}},

{ id = "faq_base", title = "Where and how do I build?", quip = "Location, location, no fires.", items = {
  {"Where should I live?", "Best: the edge of a savanna with beefalo and rabbits, near a forest. Nearly as good: about a screen from the Pig King. Also good: a crossroad of paths in the middle of the map. Bad: swamp (unless you're Wurt), desert, deep forest, near spider dens (unless you're Webber or Wendy)."},
  {"Does my character change that?", "Yes. Wurt: swamp. Webber: spider dens, never pigs. Wendy: near spiders. Wickerbottom: near reeds. WX-78: Pig King. Wormwood: open meadow. Walter: rocks, no bees. Your character's page has details."},
  {"What does a base need first?", "Fire Pit in the middle. Science Machine, crock pot, chest. Then Alchemy Engine, drying racks, birdcage, Icebox. Then beds, farm, Lightning Rod, Flingomatic."},
  {"How do I lay it out?", "Fire Pit in the centre with everything one or two steps away, so one light covers all. Icebox between the crock pots. Racks and farm on the outside. Grass, twigs and berries far from the fire, in rows. Leave a wide empty path in: you'll want to run through it."},
  {"How do I keep it from burning down?", "Nothing that burns within 4 steps of a campfire. Lightning Rod by spring. Flingomatic by summer. No torches while walking through grass. Never kill a red hound at home."},
  {"How do I move plants home?", "Shovel. Grass and berry bushes need manure before they produce. Saplings don't. Do it before winter so they're ready in spring."},
  {"How does farming work?", "Plant the same crop in groups of 4 or more, water it, and mix three crops that feed each other. See 'Farm layouts' in this book for ready-made plans by season."},
  {"What about a farm that looks after itself?", "Bird loop: cooked monster meat into eggs into Pierogi. Bee loop: 4 bee boxes among 12 flowers. Beefalo pen: manure and wool. Spider corner: den beside tooth traps for silk and glands."},
}},

{ id = "faq_kill", title = "What can I kill?", quip = "Everything, once. You should start small.", items = {
  {"With bare hands or an axe (day 1)", "Butterflies, rabbits (with traps), moleworms, crows, one bee if you must, Gobblers. No armour needed."},
  {"With a spear (day 3)", "Single spiders, single frogs, catcoons, one hound at a time, batilisks. Two hits, step back."},
  {"With a spear and Log Suit (day 5)", "Small spider dens, small hound packs, pengulls one by one, a lone pig, Volt Goats one at a time, MacTusk once his hounds are dead."},
  {"With helmet, Log Suit and healing (day 12)", "Koalefants, tentacles, Tallbirds, clockworks one at a time, beefalo in a pinch, Krampus, Spider Queen."},
  {"With a Ham Bat, spare armour and 5 to 10 Pierogi (day 30)", "The first winter giant, and the spring and autumn ones. Practise the dodge. One person can do it, two make it easy."},
  {"As a team with strong gear (year 2 and later)", "The sleeper in the magma, the Bee Queen, the Red One, the horned guardian. Read their pages first."},
  {"What shouldn't I touch?", "Beefalo in mating season, Merm villages, Killer Bee hives, several Tallbirds at once, and Glommer. Never Glommer."},
  {"How much damage does my weapon do?", "Axe 27, spear 34, Tentacle Spike 51, Ham Bat 59.5 when fresh, Dark Sword 68. A spider has 100 health, a hound 150, a tentacle 500, the first winter giant 4000."},
}},

}
