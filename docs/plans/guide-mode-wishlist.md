# Guide Mode: wishlist and build order

Everything asked for, old ideas recovered from the repo, and a suggested order to build it.
Status notes come from reading the code (main at DEV-4.21.1), not from playing it.
Items marked **(suggestion)** are proposals, not decisions.

**Goal:** a new player always knows how to stay alive, what they just found, and what to aim for next.

## 1. Keep as is

- [x] Tower teleport and towers revealing areas
- [x] Scout mode's behaviour, spyglass look and progress bar

## 2. Small changes

- [ ] Teleport costs 25 sanity or more (now 15). The number is in both `modmain.lua` and
      `towernetworkscreen.lua`; keep it in one place. Max sanity is 200 for Wilson, 150 Wurt,
      120 Willow and Wigfrid, 100 Webber, 75 Wes, so a flat 25 is a third of Wes's bar.
- [ ] New tower art. Today it is the pig house with Winona's spotlight stacked on top.
- [ ] Move random chests, boxes and daily events into a separate mod. They are still live here:
      a box can appear weekly, and the daily roll can pick a spider ambush or hound wave,
      which is rough on beginners.
- [ ] Fix the known bugs (section 8)

## 3. The narrator

- [ ] Speaks the moment you spawn
- [ ] After about a day, suggests good base spots
- [ ] Advice depends on the character: Wurt near the swamp, Webber near spiders,
      characters pigs like near pigs or the Pig King
- [ ] Lines never cut each other off and match what is happening
- [ ] Decide: good guy or bad guy?

What exists: Maxwell and Charlie text bubbles on the unmerged branch `feature/dnd-master-layer2`.
Why it felt wrong:
- Only two things trigger it: someone joining, and every 10th day. Boss, death and treasure
  lines are written but nothing plays them.
- When anyone joins, everyone gets the greeting.
- A new line cuts off the current one.
- The portrait overlaps the bubble, and Charlie shows as a grey square.
- Every line is flavour; none gives advice.
- There is no voice audio, so there was nothing to sync to.

## 4. Hints

**Survival**
- [ ] The map and exploring; light and dark
- [ ] Healing: early, mid-game, and sustainable
- [ ] Food, sanity and health help when that bar is running low
- [ ] Crock pot lesson after picking up about 3 foods

**Discoveries**
- [ ] Cobbled road: may lead to the Pig King or a pig village; the Pig King is a great base spot
- [ ] Swamp reeds: grab every one, cannot be dug up and replanted, needed for healing items
- [ ] Statue pieces and other major landmarks, explained when first seen

**Items**
- [ ] First time you see any item: its main use, how it helps, how it can hurt
- [ ] First time you see a food: whether it makes a really good crock pot dish

**Inspect to learn more**
- [ ] Inspecting replays the hint
- [ ] Then go deeper: question tree, info chart, ways experts exploit it, maybe a video link

## 5. The guidebook

- [ ] Searchable, neat, openable any time
- [ ] Farm layouts: classic, and "glitch" farms for unlimited food
- [ ] Pearl's quest: every step and your progress, viewable any time
- [ ] Boss guides for seasonal and main bosses. Later bosses are sketched so they aren't
      spoiled; early ones can use screenshots.

## 6. "What's the objective?" (after you can survive)

- [ ] Fill the gap before Deerclops (around day 30 on default settings)
- [ ] Point players to: caves, better light, speed upgrades, new tech, loot, endgame boss prep

## 7. Asked for or planned earlier

| Idea | Where it is now |
|---|---|
| Goal-oriented DST with a DnD-style game master, quest chains, team levels and real endings | `CLAUDE.md` |
| 35-day challenge plan: a goal for nearly every day up to Deerclops | `docs/challenges/README.md`; days 1 and 2 written in detail |
| "Teach through play"; early rewards are hints, not items | Same document |
| On-screen objective tracker | Built, then removed from main; `feature/challenges-ui` |
| Shared mission panel with progress bars, timers and 16 missions | `claude/mission-tracking-ui-FY8Ee`, unmerged |
| Boss events with warnings and themed rewards | `feature/boss-rewards-and-tests`, unmerged |
| Bigger loot packs and seasonal loot | `feature/chests-and-events`; belongs in the separate chest mod |
| Scrolling tower list | `claude/fix-teleport-panel-scroll-Wd8l9`, unmerged |
| Indicator fix, warnings before hostile spawns | PR #4, open |
| See-through scout overlay | `claude/scout-mode-visibility-events-oCTs2`, unmerged |
| Teleport cooldown | Postponed ("let's do cool down later") |
| Craftable towers; towers locked until a chest is opened | Early version, February branches |
| Custom items, mobs, bosses, animations and sounds | `CLAUDE.md` future goals |

The 35-day plan is mostly section 6 already. Reuse it.

## 8. Known bugs

- [ ] Daily events fire only every other day
- [ ] Using a second tower while scouting leaves you permanently fast and the first tower stuck
- [ ] Leaving the game while scouting leaves that tower stuck "in use"
- [ ] A bad teleport request takes the sanity and then errors
- [ ] Tower names change on reload while the network list keeps the old ones
- [ ] `/spawntowers force` leaves ghost towers in the list
- [ ] "Biome" names are sometimes internal ones ("Bearger's Beeeees!")

## 9. How to build it (suggestion)

It is not infinite if the code stays small and the rest is a list. Build one hint system once;
every hint after that is a row in a table:

```lua
reeds = {
    trigger = "first_seen", prefab = "reeds",
    short = "Reeds! Grab every one. You can't dig them up and replant them.",
    more  = "Reeds make papyrus. Papyrus and honey make healing poultices.",
}
```

- **Few triggers:** time of day, first pickup, first sight, entering an area, a bar running low, inspect.
- **One queue:** one hint at a time, urgent ones first, each shown once per player and saved.
- **One bubble and one guidebook:** both read the same table, so nothing is written twice.
- **Automatic checks:** a script confirms every item name exists in the game and no text is missing.

What the game already offers:
- Events for picking up items, stats changing and changing area.
- A built-in Scrapbook that records what you have seen and inspected. Check it before
  building the guidebook, so ours adds strategy instead of repeating it.
- Pearl's tasks and which are finished, kept on the server. The tracker has to send that to players.

### Order

1. **Clean up:** bugs, 25 sanity, move chests and events out.
2. **Hint system with 5 hints:** spawn, first dusk, low food, 3 foods, reeds. Play it. Fix the feel
   before writing more.
3. **Survival set:** about 20 hints, plus base advice per character.
4. **Discoveries and inspect:** landmarks, then common items and foods.
5. **Guidebook:** search, farm layouts, Pearl tracker.
6. **Goals:** the 35-day plan and mid-game objectives.
7. **Boss pages** with sketches.

Tower art can happen at any point; it needs drawing, not code.

### Decisions needed

1. Narrator: good guy or bad guy? Suggestion: Maxwell, smug but his advice is always true.
   The lines and portrait already exist.
2. Teleport: flat 25, or a share of max sanity so it is fair to Wes and Webber?
3. Hints per player or shared by the team? Suggestion: per player.
