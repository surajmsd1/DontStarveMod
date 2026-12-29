-- Bosses stay sketches until somebody meets them. Each has:
--   rumour = what the guidebook shows beforehand (no name, no picture, still useful)
--   normal quip/good/bad/tip/more = shown once met, or when the reader asks to be told
return function(E)
local function B(id) return function(t)
  t.cat = "boss"; t.party = true; t.pri = t.pri or 98; t.secret = true;
  E(id)(t)
end end

B "deerclops" { order = 1, when_met = "Winter",
  rumour = { name = "The One-Eyed Winter Thing", quip = "Something walks when the snow is deep. It dislikes houses.",
    when = "Winter, from about day 30. You'll hear it groan before you see it.",
    prep = "Log Suit and helmet, a spear or better, 5 healing foods, and warm clothes.",
    hint = "It cares more about buildings than about you. When you hear it, leave your base and wait outside." },
  quip = "There you are, Eyeball. They said you were tall.",
  good = "Its eye makes the Eyebrella: perfect rain cover and summer shade for the rest of your life.",
  bad  = "4000 health, 75 damage, freezes whoever it hits, and it smashes every building near it.",
  tip  = "Lead it away from base. It lifts both arms, you step back, it hits the ground, you hit 3 times. Repeat about 40 times.",
  more = {
    {"The rhythm", "Its swing is slow and wide. Walk backwards out of range as the arms go up. With a cane or good shoes you'll never be hit. After its slam you get 3 or 4 spear hits."},
    {"Heat matters", "Each hit chills you. Keep a hot Thermal Stone on you, and fight in daylight."},
    {"Cheats, politely", "Beefalo, pigs or a forest of Treeguards can do most of it. So can 20 gunpowder: 4000 health is exactly twenty blasts."},
    {"Not ready?", "It leaves when winter ends. Let it wreck a decoy camp of a few walls far from home."},
  }, see_also = {"eyebrellahat", "kiting", "winter"} }

B "moose" { name = "Moose/Goose", order = 2, when_met = "Spring",
  rumour = { name = "The Honking Mother", quip = "An egg that size has a parent that size.",
    when = "Spring, near strange large nests.", prep = "Rain gear, armour, a strong weapon.", hint = "Nobody makes you go near the nest. If it lands far away from you, let it be." },
  quip = "A moose. A goose. Nobody has ever got a straight answer.",
  good = "Down feathers for a luxury tent, a big fan and lightning magic.",
  bad  = "6000 health and 75 damage, and its honk disarms you: your weapon flies off.",
  tip  = "Count to three hits, then back away. Pick your weapon up straight after every honk, or carry a second one.",
  more = { {"The young", "Mosslings hatch from the egg. Alone they're harmless. Lose their mother and they spin like tops, throwing lightning."} }, see_also = {"kiting", "spring"} }

B "antlion" { order = 3, when_met = "Summer",
  rumour = { name = "The Heat Below", quip = "The ground shakes in summer. The ground wants a present.",
    when = "All summer, in the sandstorm of the desert.", prep = "Goggles, shade, a chilled Thermal Stone.", hint = "You can fight it, or you can simply keep it happy with gifts." },
  quip = "He's not angry, he's just... no, he's angry.",
  good = "Accepts gifts! Rocks, stones and trinkets stop the earthquakes. Rare trades include desert blueprints and stone.",
  bad  = "Ignored, he opens sinkholes under your base all summer. 6000 health if you'd rather argue.",
  tip  = "Visit early in summer with trinkets or a cold Thermal Stone. Come back every several days.",
  see_also = {"desert", "summer"} }

B "bearger" { order = 4, when_met = "Autumn",
  rumour = { name = "The Sleepless Appetite", quip = "Who's been eating MY porridge? All of it. And the bowls. And the kitchen.",
    when = "Autumn, usually from the second year on.", prep = "Armour, a strong weapon, and nothing edible at the front of your base.", hint = "It's following its stomach. Food on the ground decides where it goes." },
  quip = "He only wants a snack. You are not NOT a snack.",
  good = "Its fur makes an insulated pack that keeps food cold as you walk.",
  bad  = "6000 health, 87 damage, fells whole forests by strolling, empties chests of food.",
  tip  = "Lead it through a forest: free wood for a month. Dodge the double swipe by stepping back twice, then 3 hits.",
  more = { {"The ground pound", "When he leaps, run outward. It shakes anything within a dozen steps."},
           {"Free labour", "Let him chase you through rocks and trees before you fight. He'll mine and chop more than you will in a week."} }, see_also = {"kiting", "autumn"} }

B "leif" { name = "Treeguard", see = {"leif", "leif_sparse"}, order = 5, when_met = "Any time",
  rumour = { name = "The Offended Tree", quip = "Chop, chop, chop. Did that one just turn round?", when = "After day 3, while chopping.", prep = "Pinecones in your pocket.", hint = "Apologise by planting." },
  quip = "I told you they were counting.",
  good = "6 living logs, the wood that magic is made of.",
  bad  = "3000 health and about 50 damage. Slow, but it never forgets a face.",
  tip  = "Plant pinecones right beside it: each has a chance to calm it. Or fight: one big swing, step back, two hits. Fire works too, but burns the logs.",
  see_also = {"evergreen", "researchlab3"} }

B "spiderqueen" { name = "Spider Queen", order = 6, when_met = "Any time",
  rumour = { name = "The Crowned Mother", quip = "Dens don't grow forever. One day they get up.", when = "Whenever a big den is left alone too long.", prep = "Armour, a spear, room to move.", hint = "Prune the big dens and you'll never meet her." },
  quip = "Kneel. No? Suit yourself.",
  good = "Spider hat, which makes spiders obey you, and an egg to start your own den.",
  bad  = "2500 health, 80 a hit, and she keeps giving birth to soldiers during the fight.",
  tip  = "Kill her babies first in small groups. Or lead her into pigs or beefalo. She's slow: you can always walk away.", see_also = {"spiderden", "kiting"} }

B "dragonfly" { order = 8, when_met = "Any time",
  rumour = { name = "The Sleeper in the Magma", quip = "Lovely warm bed. Terrible guest policy.", when = "Whenever you walk into the magma pools.", prep = "Several friends, fire-proof clothing, walls, two sets of armour each, 10 healing foods each.", hint = "Block the lava pools with walls beforehand and half her army can't reach you." },
  quip = "Good news: you found her. That's all the good news.",
  good = "Scales for a fireproof chest and armour, and a heap of gems of every colour.",
  bad  = "27,500 health. When enraged she burns everything around her, including the loot.",
  tip  = "Wall off the lava pools so her larvae can't get out. Fight in a circle, and freeze or sleep her when she glows.", see_also = {"icestaff", "panflute"} }

B "beequeen" { name = "Bee Queen", order = 9, when_met = "Any time",
  rumour = { name = "Her Buzzing Majesty", quip = "Under the biggest hive sits the biggest temper.", when = "Only when somebody hammers the giant hive.", prep = "Four strong fighters, or one very patient one, and a lot of Pierogi.", hint = "She never comes unless invited." },
  quip = "You HAMMERED it? On purpose?",
  good = "Royal jelly for jellybeans (over 120 health in time), a crown that helps against shadows, and wrapping to keep food fresh forever.",
  bad  = "22,500 health, 60 a hit, plus guards who focus on whoever she points at.",
  tip  = "Keep moving in big circles so the guards bunch up. Deal with guards when she screams. Lead her along a long road, never in place.", see_also = {"kiting", "healing"} }

B "klaus" { order = 7, when_met = "Winter",
  rumour = { name = "The Red One", quip = "He knows if you've been bad or good. He doesn't care. Both get coal.", when = "Winter, near a locked sack.", prep = "Two fighters, armour, and an antler from a No-Eyed Deer.", hint = "He counts as beaten once. Then count again." },
  quip = "Ho. Ho. Run.",
  good = "The Loot Stash: gems, tools, and often a tusk or a Krampus Sack.",
  bad  = "10,000 health, two enchanted deer beside him, and when he dies he gets up again with a mouth in his belly.",
  tip  = "Leave the deer alive: killing them makes him furious. Sidestep his swipes, and in the second round watch for the long jump.", see_also = {"klaussack"} }

B "malbatross" { order = 10, when_met = "Any time, at sea",
  rumour = { name = "The Storm Bird", quip = "Follow the big fish. Somebody else does.", when = "At sea, around large shoals of fish.", prep = "A sturdy boat, 3 patches, armour, ranged help.", hint = "It lives where the fish are." },
  quip = "Albatrosses are bad luck. This one is worse arithmetic.",
  good = "Feathers for the best sail in the game, and a bill that paddles like an engine.",
  bad  = "5000 health. It dives at boats and breaks the mast.",
  tip  = "Take the sail down. Fight when it lands beside you, and row clear when it charges.", see_also = {"boat"} }

B "crabking" { name = "Crab King", order = 11, when_met = "Any time, at sea",
  rumour = { name = "The Crusted Crown", quip = "A tower in the sea, with holes for jewels. How generous are you feeling?", when = "Only after you put gems in its shell.", prep = "Strong boats, cannons, friends, and Pearl's own pearl if you've earned it.", hint = "An old woman on an island lost something to him." },
  quip = "You gave him jewels. He'll give you the bill.",
  good = "The Celestial piece you need for the moon's great fight.",
  bad  = "Heals himself, freezes the sea around you, and grabs boats with giant claws.",
  tip  = "Each gem makes a different power stronger, so choose which ones you give. Put in the fewest, spread the boats, break the claws first.", see_also = {"pearl", "alterguardian", "boat"} }

B "toadstool" { order = 12, when_met = "Any time, underground",
  rumour = { name = "What Sleeps Under the Cap", quip = "That's a big mushroom. Chop it down, I dare you.", when = "When someone chops a giant toadstool cap in the caves.", prep = "Four or more fighters, axes, and a great deal of time.", hint = "The fight is about the trees, not the toad." },
  quip = "He was asleep for a hundred years. He's NOT a morning toad.",
  good = "Spores and skin for glowing mushroom lamps and sleep bombs.",
  bad  = "52,500 health, and mushroom trees he grows make him tougher and faster.",
  tip  = "Give one person an axe and one job: chop every sporecap as soon as it sprouts. Bring fire or cold for the spore clouds.", see_also = {"caves"} }

B "minotaur" { name = "Ancient Guardian", order = 13, when_met = "Any time, in the ruins",
  rumour = { name = "The Horn in the Labyrinth", quip = "It guards the door. It no longer remembers why.", when = "Deep in the ruins, at the end of the maze.", prep = "Thulecite armour, a walking cane, 10 healing foods.", hint = "Pillars are your best friends. It isn't careful at corners." },
  quip = "Ole!",
  good = "Its horn, and an ornate chest with the best ancient loot.",
  bad  = "10,000 health, 100 damage, and it charges faster than you can run.",
  tip  = "Stand in front of a pillar, wait for the charge, step sideways. It stuns itself. Then hit as much as you like and move on to the next pillar.", see_also = {"ruins", "cane"} }

B "eyeofterror" { name = "Eye of Terror", see = {"eyeofterror", "twinofterror1", "twinofterror2"}, order = 14, when_met = "Any night",
  rumour = { name = "The Watcher at Night", quip = "It has been looking at you all along.", when = "Only at night, called by a strange idol.", prep = "Space, light and armour.", hint = "It changes its mind when it gets hurt. So should you." },
  quip = "Blink first. I dare you.",
  good = "A shield that is also a weapon, and an eye mask you feed instead of repair.",
  bad  = "5000 health. In the second half it stops watching and starts biting. Two mechanical relatives are twice as tough.",
  tip  = "It charges in a line: step sideways, hit when it stops. Clear the little eyes between charges.", see_also = {"kiting"} }

B "daywalker" { name = "Nightmare Werepig", order = 15, when_met = "Any time, underground",
  rumour = { name = "The Chained One", quip = "Three pillars. Three chains. One very good reason.", when = "When someone breaks the pillars in the caves.", prep = "Dreadstone or thulecite gear, sanity food.", hint = "The pillars aren't holding the roof up." },
  quip = "You let him OUT?",
  good = "The way to dreadstone and the shadow half of the late game.",
  bad  = "10,000 health, and he drains your sanity just by being near.",
  tip  = "Keep a pillar between you when he leaps. Hit him after the slam, never before.", see_also = {"caves"} }

B "daywalker2" { name = "Scrappy Werepig", order = 16, when_met = "Any time",
  rumour = { name = "The Rubbish Collector", quip = "That heap of junk has a pulse.", when = "In the junk yard, once the chained one is loose.", prep = "Good armour and a sturdy weapon.", hint = "He's only as strong as what he pulls from the pile." },
  quip = "He redecorated. With cars.",
  good = "Scrap plans for strange machines.", bad = "10,000 health, swings scrap metal and fires a beam.",
  tip  = "Fight away from the pile so he can't re-arm. When he's holding something, dodge. When he's empty-handed, hit.", see_also = {"junkyard"} }

B "stalker_atrium" { name = "Ancient Fuelweaver", order = 17, when_met = "Endgame, underground",
  rumour = { name = "The Bones That Remember", quip = "Some skeletons are better left in pieces.", when = "Only when someone builds it in the deepest hall.", prep = "Four fighters, Night Armour or bone armour, weather-proof patience.", hint = "It cannot be hurt while it weaves. Watch the hands." },
  quip = "He's quoting poetry. This is going to hurt.",
  good = "Bone armour that blocks everything when timed, and the key that resets the whole ruins.",
  bad  = "16,000 health, a shield, bone cages and minions that heal him.",
  tip  = "Break his shield by killing his shadow hands. Kill the little woven ones before they reach him. Jump the bone rings.", see_also = {"atrium", "suspiciousmarble"} }

B "alterguardian" { name = "Celestial Champion", order = 18, see = {"alterguardian_phase1", "alterguardian_phase2", "alterguardian_phase3"}, when_met = "Endgame",
  rumour = { name = "The Moon's Answer", quip = "She has been listening. Now she'd like to reply.", when = "After three altars and a storm.", prep = "Your best team, 3 armours each, 20 healing foods each.", hint = "It dies three times. Save something for each." },
  quip = "Well, well. You actually got here. I'd clap, but I'd hate to startle it.",
  good = "The Enlightened Crown, and the moon changes the world for ever.",
  bad  = "Three bodies in a row: 10,000, then 13,000, then 14,000 health. Lasers, spikes and rolling charges.",
  tip  = "First: dodge the roll sideways. Second: stay close and circle. Third: watch the floor for the lights and never stand still.", see_also = {"moonisland", "crabking"} }

B "warg" { name = "Varg", order = 19, when_met = "Any time",
  rumour = { name = "The End of the Trail", quip = "Follow the footprints. Notice how deep they are?", when = "Sometimes, instead of an elephant, at the end of a hunt.", prep = "Armour on before the last dirt pile.", hint = "It's never alone for long." },
  quip = "Wrong trail.",
  good = "Lots of monster meat and hound's teeth.", bad = "1800 health, 50 damage, and it howls up fresh hounds every few seconds.",
  tip  = "Kill it, not the hounds: they never run out. Or run to beefalo.", see_also = {"koalefant", "hound"} }

-- Late ones: giants the moon got its hands on, and two old things from below
B "mutateddeerclops" { order = 20, when_met = "Endgame, winter",
  rumour = { name = "The One-Eyed Winter Thing, Again", quip = "You killed it. You left the body lying there. Oh, you didn't.", when = "In winter, once the sky has been torn open and the body of the first one is left where it fell.",
    prep = "Armour against the strange new kind of hurt, warm clothes, and someone to share the blame.", hint = "The light finds the body. Burn it at once, or stay for the second round." },
  quip = "It got back up. With ice in its eye socket. I'm honestly impressed.",
  good = "Pure Brilliance, and the filled cage that makes a machine against summer.",
  bad  = "6000 health, 75 damage plus 30 that ordinary armour ignores, and lances of ice from the ground.",
  tip  = "Keep moving sideways when it stabs the ground. Break its rhythm with heavy hits: it staggers for 6 seconds, and that's your turn.", see_also = {"deerclops", "lunarrift", "deerclopsward"} }

B "mutatedbearger" { order = 21, when_met = "Endgame, autumn",
  rumour = { name = "The Sleepless Appetite, Again", quip = "It ate something bright. It should have looked first.", when = "In autumn, once the sky has been torn open and the body of the first one is left where it fell.",
    prep = "Bright or dark armour, your best weapon, open ground.", hint = "It swings twice, then does something you haven't seen before. Wait for that." },
  quip = "Now he's hungry AND glowing.",
  good = "His fur and a filled cage make a pack that keeps cooked food fresh.",
  bad  = "8000 health, 87 damage plus 30 that ordinary armour ignores, and he turns round much faster than he used to.",
  tip  = "Count the swipes, step in behind him after the last. He staggers for 6 seconds when he overreaches: unload then.", see_also = {"bearger", "lunarrift", "beargerfur_sack"} }

B "mutatedwarg" { order = 22, when_met = "Endgame",
  rumour = { name = "The End of the Trail, Again", quip = "Follow the glow. No, don't.", when = "Once the sky has been torn open and the body of the pack's mother is left where it fell.",
    prep = "Warm clothes, bright or dark armour, a fast weapon.", hint = "It breathes. Don't be in front when it does." },
  quip = "Who let the dog... back?",
  good = "Pure Brilliance, and the filled cage for a gun that shoots teeth.",
  bad  = "3000 health, 50 damage plus 30 that ordinary armour ignores, and a breath of cold fire.",
  tip  = "Circle to its side when the head goes down: the fire comes out of the front only, about every 8 seconds.", see_also = {"warg", "lunarrift", "houndstooth_blowpipe"} }

B "worm_boss" { order = 23, when_met = "Later on, underground",
  rumour = { name = "The Deep Rumble", quip = "That's not an earthquake. Earthquakes don't lick their lips.", when = "In the caves, some weeks into a world.",
    prep = "Armour, a good weapon, and room to run. A pillar won't save you.", hint = "It's long. Only fight the bits that are standing still." },
  quip = "It has a front. It has a back. Both of them are hungry.",
  good = "It coughs up everything it ever swallowed: tools, gems, somebody's hat.",
  bad  = "5000 health, and it swallows people whole. You come out the other end. Changed.",
  tip  = "Don't touch it while it moves: the spines hurt. Hit head or tail when it stops, and get off the ground it's about to burst out of.", see_also = {"worm", "caves"} }

B "toadstool_dark" { order = 24, when_met = "Any time, underground",
  rumour = { name = "What Sleeps Under the Other Cap", quip = "This one had a bad dream. About you.", when = "When something small and very ill bursts beside the sleeping cap, and somebody chops it that same day.", prep = "The best armour there is, six friends, a whole day.", hint = "Do the ordinary one twice first. Then ask yourself why." },
  quip = "Oh, you woke the OTHER one. How marvellous.",
  good = "Bragging rights nobody can take from you, and a better loot table.",
  bad  = "Almost 100,000 health, and its caps grow faster than you can chop.",
  tip  = "Two people chop, nobody else touches an axe. Weather staffs and catapults do the rest.", see_also = {"toadstool", "mushroomsprouts"} }
end
