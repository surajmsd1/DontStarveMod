-- One page per playable character. `see` is empty: shown once when you spawn as them.
return function(E)
local function C(id) return function(t)
  t.cat = "character"; t.pri = 51; t.see = {}
  t.when = function(s) return s.character == id and s.t > 8 end
  E("char_"..id)(t)
end end

C "wilson" { name = "Wilson", quip = "The scientist! My first guest. You still owe me a door.",
  good = "Beard: it keeps you warm in winter and shaves into hair for a Meat Effigy, which brings you back from death.",
  bad  = "No other gift. Everybody else does something better, but nobody has fewer problems.",
  tip  = "Let the beard grow from day 1 and shave on day 16. Do it again before winter and you go in warm.",
  base = "Anywhere. A savanna edge near beefalo or the Pig King suits you best.",
  more = { {"With friends", "You can craft everything from day one and have no diet, so be the one who builds the base while the specialists roam."} } }
C "willow" { name = "Willow", quip = "She likes fire. Fire likes everyone. What could go wrong?",
  good = "Never without light: your lighter never runs out. Fire hardly hurts you, and Bernie fights for you when you're losing your mind.",
  bad  = "Only 120 sanity, and you freeze faster in winter.",
  tip  = "Carry Bernie. When sanity drops, put him on the ground and let him take the hits.",
  base = "Away from dense forest. You know why.", more = { {"First week", "You don't need torches, so use the grass for traps and a backpack."} } }
C "wendy" { name = "Wendy", quip = "Brought your sister, I see. She's lovely. She's see-through.",
  good = "Abigail fights with you, hits everything around her at once and gets stronger at dusk and night. Spiders and bees are easy for you.",
  bad  = "You do 25% less damage with your own hands.",
  tip  = "Summon Abigail from her flower as soon as it's ready. Let her pull a group together, then hit the edges.",
  base = "Close to spider dens: you can harvest them daily like nobody else.",
  more = { {"Great for beginners", "Let Abigail do the fighting, and learn to dodge while she does."}, {"Care for her", "If she falls she needs days to recover. Soothe her to call her closer when she's hurt."} } }
C "wolfgang" { name = "Wolfgang", quip = "Such muscles. Such fear of the dark. We'll have fun.",
  good = "Mighty, you hit up to twice as hard. The best simple fighter in the game.",
  bad  = "You turn wimpy without exercise, and monsters and darkness scare you more than others.",
  tip  = "Lift dumbbells while you walk. Keep the strength meter up before a fight.",
  base = "Near food. A big man is a hungry man: 200 stomach.", more = { {"With friends", "Be the boss fighter. Let somebody else carry spare Pierogi for you."} } }
C "wx78" { name = "WX-78", quip = "It insults everyone. We get on brilliantly.",
  good = "Slot in circuits for speed, health, light or cold. You don't mind spoiled food at all.",
  bad  = "Water damages you. Rain is not weather, it's an attack.",
  tip  = "Craft a bio scanner, scan animals, and build circuits. Eat what others throw away.",
  base = "Near the Pig King for pig skin (umbrellas) and gold.", more = { {"Before spring", "Umbrella, rain hat or both. Nothing else is as urgent."} } }
C "wickerbottom" { name = "Wickerbottom", quip = "A librarian. Finally, someone who might read my tips.",
  good = "You start with a Science Machine in your head, and your books grow crops, call birds and summon tentacles.",
  bad  = "You can't sleep in a tent, and stale food does you little good.",
  tip  = "Collect every reed you see. Each book needs papyrus.",
  base = "Close to a swamp, but not in it: reeds are your gold.", more = { {"With friends", "Birds of the World for unlimited feathers and seeds; Applied Horticulture to grow a whole farm in seconds."} } }
C "woodie" { name = "Woodie", quip = "He talks to his axe. The axe is the clever one.",
  good = "Lucy chops trees faster than any tool and never breaks. Wood is never a problem for you.",
  bad  = "Cursed: chop too much or see a full moon and you become a beast for a while.",
  tip  = "As the beaver you can eat wood and chew rocks. As the goose you cross water. As the moose you fight.",
  base = "At the edge of a big forest.", more = { {"Drop your things", "When you transform you can't use your bag. Put things away before a full moon."} } }
C "wes" { name = "Wes", quip = "You picked Wes. On purpose. I respect it. I don't understand it.",
  good = "Balloons that distract enemies, and the glory.",
  bad  = "Fewer hit points, less hunger, less sanity, less damage. Hounds pick you twice as often as anyone else.",
  tip  = "Play as everyone else plays, only more careful. Armour always.",
  base = "Beside a friend.", more = { {"First time?", "Wes is hard mode. If you're new, go back to the portal and pick Wilson, Wendy or Wickerbottom."} } }
C "waxwell" { name = "Maxwell", quip = "Me! Splendid choice. Impeccable. Do try not to break us.",
  good = "Shadow servants chop, mine and fight for you, and you recover sanity by yourself all day.",
  bad  = "75 health. One bad fight and we're both dead.",
  tip  = "Open the Codex Umbra. Send out shadow workers from day one while you gather food.",
  base = "Next to rocks and trees, so the servants have work.", more = { {"Never without armour", "Log Suit and helmet at once: 80% off 75 health is the difference between two hits and ten."} } }
C "wathgrithr" { name = "Wigfrid", quip = "All the world's a stage. Most of it bites.",
  good = "Hits 25% harder, takes less damage, heals a little from fights, and starts with a spear and helmet.",
  bad  = "Eats only meat. No berries, no vegetables. No Pierogi? Yes, those are fine: they count as meat.",
  tip  = "Set rabbit traps on day one and hunt instead of gathering. Your helmets are the best cheap gift you can give friends.",
  base = "Savanna: rabbits below, beefalo beside.", more = { {"A dish that works", "Meatballs, Honey Ham, Meaty Stew, Pierogi and jerky all count as meat."} } }
C "webber" { name = "Webber", quip = "A boy in a spider. Or a spider in a boy. I lost the paperwork.",
  good = "Spiders are your friends. You may eat monster meat without harm, and you build and upgrade dens yourself.",
  bad  = "Pigs attack you on sight, bunnymen as well, and 100 sanity isn't a lot.",
  tip  = "Give a spider meat and the nest follows you into battle. Never go near a pig village.",
  base = "Beside spider dens. Your own army, silk and glands every day. Far from the Pig King!",
  more = { {"With friends", "Your spiders attack them. Warn them, or shave a gap in the web to walk through."} } }
C "winona" { name = "Winona", quip = "Charlie's sister. I'd rather not discuss it.",
  good = "Crafts very fast, repairs clothes and boats with trusty tape, and builds catapults that defend a base.",
  bad  = "Fast crafting makes you hungry. That's it. Not much of a weakness.",
  tip  = "Build generators and catapults by winter: hounds stop being your problem.",
  base = "Somewhere permanent, near gold and stone.", more = { {"A favour from the dark", "The dark's first blow misses you. Use that second to light a torch."} } }
C "warly" { name = "Warly", quip = "Finally, table service.",
  good = "Cooks dishes nobody else can and spices that make friends stronger. Your pot fits in your backpack.",
  bad  = "Eats only cooked pot dishes, never the same twice in a row for full value, and gets hungry with a big stomach.",
  tip  = "Get 3 cut stone and 6 charcoal together at once? No need: carry your portable pot from the start and find ingredients on the way.",
  base = "Close to rabbits, bees and a pond. Variety is everything.", more = { {"Learn four dishes", "Meatballs, Butter Muffin, Fish Sticks and Honey Ham, then go around in a circle."} } }
C "wormwood" { name = "Wormwood", quip = "A plant that walks. The butterflies are thrilled.",
  good = "Plants seeds straight into the ground without a farm, and plants cheer you up.",
  bad  = "Food doesn't heal you, and fire hurts you a lot.",
  tip  = "Heal with salves, poultices, compost wraps and sleep. Plant every seed you find from day one.",
  base = "A flat green meadow you can cover in crops. Far from anything that burns.", more = { {"In spring", "You bloom: faster, but hungrier. Do your long trips then."} } }
C "wortox" { name = "Wortox", quip = "An imp with sticky fingers. Do count the silver.",
  good = "Hops short distances by spending souls, dodges any attack, and drops souls to heal everyone near.",
  bad  = "Real food only gives you half. Eating souls costs you sanity.",
  tip  = "Kill easy things (butterflies, spiders) to collect souls, and use one to heal a friend: 20 health to each hurt player around.",
  base = "Anywhere. You're the travelling healer.", more = { {"Watch the count", "Too many souls at once and they burst out of you. Around 20 is the most you can hold."} } }
C "wurt" { name = "Wurt", quip = "A small swamp monster with a library card. Adorable. Damp.",
  good = "Merms are your family, the swamp doesn't slow you, and rain is nice.",
  bad  = "Never eats meat, and pigs hate you.",
  tip  = "Live on Meatball-free dishes: Butter Muffin, Dragonpie, Trail Mix. Take kelp and durian too.",
  base = "The SWAMP. The very place I tell everyone else to avoid. Build merm houses, feed a merm to be king, and own an army.",
  more = { {"King of the Merms", "Build the royal rug, lead a merm onto it and feed him. With a king alive, all merms are stronger and you have more health."} } }
C "walter" { name = "Walter", quip = "A boy scout and a monster dressed as a dog. He hasn't noticed.",
  good = "Woby is a fast mount and a walking bag. Your slingshot hits from afar, and darkness doesn't scare you.",
  bad  = "Getting hurt costs you sanity, and bees hurt you double.",
  tip  = "Feed Woby monster meat until she's big, then ride everywhere. Fight at a distance.",
  base = "Close to rocks for pebbles. Away from bees.", more = { {"Campfire stories", "Tell one at night and everyone sitting around recovers sanity."} } }
C "wanda" { name = "Wanda", quip = "She thinks she can run out of time on purpose. Charming.",
  good = "Your health is your age. Old, you hit very hard. Your watches teleport you and bring back the dead.",
  bad  = "Food and salves don't heal you. Only the Ageless Watch does, and the clock always runs.",
  tip  = "Always keep an Ageless Watch ready. Every tick costs you, so stay above 'old' until you can dodge well.",
  base = "Anywhere with ways to teleport back. Mark it with a Backtrek Watch.", more = { {"First time?", "One of the hardest characters for beginners. Fun after your second winter."} } }

end
