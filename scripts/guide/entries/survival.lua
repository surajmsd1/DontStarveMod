-- Things that happen TO you. `when(s)` reads the snapshot built by the game (see brain.lua).
return function(E)

E "welcome" { cat = "basics", pri = 99, when = function(s) return s.t > 3 and s.day <= 2 end, title = "Say, pal...",
  quip = "...you don't look so good. Night is coming. You should find something to eat before it finds you.",
  good = "I'll whisper things as you go. Press [G] any time to open my little book.",
  bad  = "You've got about 8 minutes of day one, and the dark at the end of it kills.",
  tip  = "Today: 20 twigs, 20 grass, 4 flint, any food you see. Then make an axe, then a torch.",
  see_also = {"faq_now", "faq_dying"} }

E "dusk" { cat = "basics", pri = 90, title = "It's getting dark", when = function(s) return s.phase == "dusk" and not s.cave and s.day <= 3 end,
  quip = "Oh look. The sun is leaving you. They all do.",
  good = "You still have a few minutes to prepare, and dusk is when you should.",
  bad  = "Total darkness comes next. Without light something will hit you for 100.",
  tip  = "Have a campfire ready (3 grass, 2 logs) or a torch (2 grass, 2 twigs). Stop exploring, cook what you have.",
  see_also = {"campfire", "charlie", "lightsources"} }

E "dark" { cat = "basics", pri = 100, title = "LIGHT. NOW.", when = function(s) return s.indark and s.phase ~= "day" end, again = 240,
  quip = "Hear that? She's right behind you.",
  good = "You have about 5 seconds, and a torch takes one.", bad = "She hits for 100 every few seconds.",
  tip = "Torch: 2 grass, 2 twigs. Craft it this instant. Or run to any fire.", see_also = {"charlie", "torch"} }

E "charlie" { cat = "basics", pri = 97, secret = true, title = "You've met Charlie", when = function(s) return s.hitbydark end, party = true,
  quip = "We used to work together. She's changed.",
  good = "Any light stops her, even a firefly. She only exists where it's completely dark.",
  bad  = "100 damage and 20 sanity a hit. Two hits finish nearly everyone.",
  tip  = "Always carry 2 grass and 2 twigs you never use for anything else.", see_also = {"lightsources", "torch"} }

E "hungry" { cat = "basics", pri = 92, title = "Your stomach is complaining", when = function(s) return s.hunger < .33 and s.hunger > .08 end,
  quip = "The name of the place was a hint.",
  good = "There's time: a third of your stomach lasts about two thirds of a day.",
  bad  = "At zero you lose health every second.",
  tip  = "Berries, carrots, cooked anything. Better: 1 meat and 3 berries in a crock pot. Traps on rabbit holes work while you do something else.",
  see_also = {"faq_heal", "crockpot", "rabbit"} }
E "starving" { cat = "basics", pri = 99, title = "You are starving", when = function(s) return s.hunger <= .02 end, again = 480,
  quip = "One rule. There was ONE rule. It's on the box.",
  good = "Any food at all stops it immediately.", bad = "You lose more than 1 health a second. You've got under two minutes.",
  tip = "Eat whatever you have, even seeds. Then petals, berries, carrots. Not raw monster meat.", see_also = {"faq_heal"} }

E "lowhealth" { cat = "basics", pri = 98, title = "You're nearly dead", when = function(s) return s.health < .3 and s.health > 0 end, again = 960,
  quip = "Don't die yet. I'm just starting to enjoy this.",
  good = "Butterfly wings, blue caps and spider glands all heal on the spot.", bad = "At this health one more mistake ends it.",
  tip = "Stop fighting and walk away: most things give up. Wings heal 8, a raw blue cap 20, a salve 20.", see_also = {"healing", "blue_mushroom", "butterfly"} }

E "sanity" { cat = "basics", pri = 91, title = "Your mind is slipping", when = function(s) return s.sanity < .6 and s.sanity > .15 and not s.lunar end,
  quip = "The shadows have eyes now? How normal of them.",
  good = "It comes back easily: flowers, cooked green caps, jerky, sleep, a Garland, good company.",
  bad  = "Below about 15% the shadows become real and bite.",
  tip  = "Pick flowers (+5 each). Wear a Garland. Cook green caps (+15). Stay by light at night.",
  more = { {"What drains you", "Darkness, being wet, standing near monsters, raw meat, digging graves, wormholes, magic things."},
           {"What restores you", "Taffy 15, jerky 15, cooked cactus 15, cooked green cap 15, Ice Cream 50. A tent overnight: nearly all of it."} },
  see_also = {"flowerhat", "green_mushroom", "tent", "nightmarecreature"} }
E "insane" { cat = "basics", pri = 98, title = "You've lost it", when = function(s) return s.sanity <= .15 and not s.lunar end,
  quip = "Welcome to my side of the curtain.",
  good = "The shadows drop Nightmare Fuel, if you can beat them.", bad = "Up to 50 damage a bite, and they follow you anywhere.",
  tip = "Eat something soothing now: cooked green caps, jerky, taffy. Pick any flower. Don't stand and fight without armour.", see_also = {"sanity", "nightmarecreature"} }

E "wet" { cat = "basics", pri = 78, title = "You're getting soaked", when = function(s) return s.moisture > 25 end,
  quip = "Soggy. It suits you.", good = "A fire dries you, and trees shelter you from the rain.",
  bad = "Wetness drains sanity, chills you, spoils food faster, and tools slip from your hands.",
  tip = "Stand under a big tree or by a fire. Pretty Parasol (4 twigs, 3 grass, 6 petals) needs no science.", see_also = {"umbrella", "spring"} }

E "freezing" { cat = "basics", pri = 98, title = "You're freezing", when = function(s) return s.temp < 6 end, again = 960,
  quip = "Blue is your colour.", good = "Any fire fixes it in seconds. You don't lose health until you hit zero.",
  bad = "At zero you die within two minutes.", tip = "Light a campfire or a torch, or set fire to a tree. Then make a Thermal Stone and a Winter Hat.", see_also = {"heatrock", "winterhat", "winter"} }
E "overheating" { cat = "basics", pri = 98, title = "You're overheating", when = function(s) return s.temp > 63 end, again = 960,
  quip = "Medium rare.", good = "Shade, ice and cold fires all help straight away.",
  bad = "At 70 degrees you start losing health.", tip = "Get under a tree. Eat ice. Chill a Thermal Stone in an Icebox, hold an umbrella.", see_also = {"summer", "coldfire", "heatrock"} }

E "autumn" { cat = "basics", pri = 58, when = function(s) return s.season == "autumn" and s.day >= 3 end, title = "Autumn",
  quip = "The gentle season. Enjoy it. It's how I get people to stay.",
  good = "20 mild days: everything grows and nothing freezes.", bad = "It ends on day 21, and hounds come from about day 5.",
  tip = "By day 21 you want: base with fire pit, crock pot, 2 drying racks, armour, Winter Hat and Thermal Stone.", see_also = {"faq_now", "winter"} }
E "winterwarn" { cat = "basics", pri = 85, party = true, title = "Winter is close", when = function(s) return s.season == "autumn" and s.daysleft <= 5 and s.day > 8 end,
  quip = "Smell that? Snow. And under it, something bigger.",
  good = "You have about 5 days, enough to be ready.", bad = "Berries, grass, carrots and ponds all stop. Nights get long.",
  tip = "Fill a chest with 40 grass and 40 twigs. Dry 10 meat. Make 2 Thermal Stones and a Winter Hat for each of you.", see_also = {"heatrock", "winterhat", "meatrack"} }
E "winter" { cat = "basics", pri = 88, party = true, title = "Winter", when = function(s) return s.season == "winter" end,
  quip = "The quiet season. It muffles the screaming.",
  good = "Koalefants are warm, MacTusk is out with his tusks, and there's no rot outside.", bad = "You freeze in minutes without warm gear, days are short, plants stop growing.",
  tip = "Go out in short loops with a hot Thermal Stone. Eat meat and jerky. Around day 30 you'll hear something heavy: leave your base.",
  see_also = {"heatrock", "deerclops", "walrus"} }
E "spring" { cat = "basics", pri = 88, party = true, title = "Spring", when = function(s) return s.season == "spring" end,
  quip = "Everything's in love and it's raining frogs.", good = "Everything grows fast: best farming of the year.",
  bad = "Near-constant rain, lightning, angry bees and angry beefalo.",
  tip = "Umbrella or rain hat, Lightning Rod by the base, stay away from red-bottomed beefalo. Cook with ice instead of honey.", see_also = {"umbrella", "lightning_rod", "farming"} }
E "summer" { cat = "basics", pri = 88, party = true, title = "Summer", when = function(s) return s.season == "summer" end,
  quip = "Lovely weather for spontaneous combustion.", good = "Long days. Cactus blooms. Dragon fruit thrives.",
  bad = "You overheat, and things in your base catch fire by themselves.",
  tip = "Ice Flingomatic at base, a chilled Thermal Stone in the bag, umbrella out. Or spend the whole season in the caves.", see_also = {"firesuppressor", "coldfire", "caves", "antlion"} }

E "hounds" { cat = "basics", pri = 99, party = true, title = "Growling in the distance", when = function(s) return s.houndwarning end,
  quip = "Do you hear that? I ordered dogs.",
  good = "You've got up to 2 minutes to get ready. Beefalo and pigs will gladly help.", bad = "They hunt each of you, and there'll be more of them next time.",
  tip = "Armour on, healing ready. Stand among beefalo or behind tooth traps, fight one at a time: step back from the lunge, hit twice.", see_also = {"hound", "trap_teeth", "beefalo"} }

E "wormattack" { cat = "basics", pri = 99, party = true, secret = true, title = "Something is digging", when = function(s) return s.wormwarning end,
  quip = "That isn't your stomach. It's somebody else's.",
  good = "Up to 2 minutes' warning, the same as hounds upstairs.", bad = "Long, hungry, 900 health, and it comes out of the floor.",
  tip = "Armour on, stand in the light, keep moving. When it bursts out, step back, let it miss, hit it while it's stretched out.", see_also = {"worm", "kiting"} }

E "fullmoon" { cat = "basics", pri = 84, party = true, title = "Full moon", when = function(s) return s.fullmoon and s.phase ~= "day" end,
  quip = "Isn't she bright? Pigs think so.", good = "So bright you don't need a light tonight. Glommer's flower opens at his statue.",
  bad = "Pigs don't stay themselves, and broken statues grow restless.", tip = "Keep out of pig villages until sunrise. Mushrooms and statues behave oddly: worth a look, from far away.", see_also = {"glommer", "pigman", "suspiciousmarble"} }

E "lightning" { cat = "basics", pri = 60, title = "Thunder", when = function(s) return s.raining and s.season == "spring" and s.day > 20 end,
  quip = "Tallest thing in the field? Bold.", good = "It charges Volt Goats and WX-78.", bad = "A strike sets trees and bases alight.", tip = "Lightning Rod: 4 gold and 1 cut stone.", see_also = {"lightning_rod"} }

E "ghosthelp" { cat = "basics", pri = 100, title = "You're a ghost", when = function(s) return s.ghost end, again = 1920,
  quip = "Well. That happened. I did say things.",
  good = "It's not over. A friend can revive you, and there may be other ways nearby.",
  bad  = "While you float about, everybody alive slowly loses sanity.",
  tip  = "Find a Touch Stone, a Meat Effigy or a friend with a Telltale Heart (3 grass and a spider gland). Haunt things to pass the time.",
  more = { {"Get your stuff", "Everything you had is lying where you died. Go straight back, in daylight, wearing something."} },
  see_also = {"touchstone", "reviver", "resurrectionstatue"} }

E "attacked" { cat = "basics", pri = 90, title = "Ow", when = function(s) return s.hits >= 1 and s.day <= 10 and not s.indark end,
  quip = "Fascinating technique. Have you considered moving?",
  good = "Nearly every monster has a rhythm: it swings, then rests. The rest is yours.",
  bad  = "Trading blows always loses. You have 150 health. They have friends.",
  tip  = "Step back when it winds up, let it miss, hit 2 or 3 times, step back again. That's called kiting.", see_also = {"kiting", "armorwood"} }

E "bagfull" { cat = "basics", pri = 55, title = "Pockets full", when = function(s) return s.freeslots == 0 and not s.backpack end,
  quip = "You're hoarding. I approve, it slows you down.", good = "A backpack adds 8 slots for 4 grass and 4 twigs.",
  bad = "Whatever you can't carry stays where it is.", tip = "Drop flowers, spare seeds and extra stone. Build a Science Machine (1 gold, 4 logs, 4 rocks) and make the backpack.", see_also = {"backpack", "treasurechest", "researchlab"} }

E "day2" { cat = "basics", pri = 66, title = "You made it to day 2", when = function(s) return s.day == 2 and s.phase == "day" end,
  quip = "You lived. I had money on it. The other way.", good = "Now you know a night. The rest are the same, only longer.", bad = "Yesterday's food won't last the day.",
  tip = "Today: explore along the paths, find gold for a Science Machine, find meat. Look for a place to live.", see_also = {"faq_now", "faq_base"} }
E "day5" { cat = "basics", pri = 66, title = "Day 5", when = function(s) return s.day >= 5 and s.day < 9 and s.phase == "day" end,
  quip = "Nearly a week! The dogs have been told.", good = "Hounds come in small numbers at first: one or two.", bad = "They come soon.",
  tip = "Log Suit and spear by tonight. Decide where you live. Get the crock pot going.", see_also = {"hound", "armorwood", "faq_base"} }
E "day10" { cat = "basics", pri = 66, title = "Day 10", when = function(s) return s.day >= 10 and s.day < 14 and s.phase == "day" end,
  quip = "Ten days! You've outlived my patience.", good = "Halfway through autumn: a good time for an Alchemy Engine, drying racks and a bird.",
  bad = "10 days until winter.", tip = "Get 4 beefalo wool and 4 silk for a Winter Hat, 10 stone for a Thermal Stone.", see_also = {"researchlab2", "meatrack", "birdcage", "winterhat"} }
E "day21goals" { cat = "basics", pri = 60, title = "Bored?", when = function(s) return s.day >= 24 and s.phase == "day" and not s.winterdanger end,
  quip = "Warm, fed, alive. How dull. Shall we find you some trouble?", good = "The world is much bigger than your base.", bad = "The next things can really kill you.",
  tip = "Pick one: tame a beefalo, meet Pearl by boat, go down a sinkhole, hunt MacTusk, or mend the broken statues.", see_also = {"faq_now", "pearl", "caves", "walrus"} }


end
