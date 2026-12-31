# Mystery Box Mod - Development Guidelines

## Project Vision
Transform DST from survival grind into goal-oriented gameplay for expert players. The Mystery Box acts as a DnD gamemaster - triggering events, quests, and challenges.

## Core Principle: Build It Right The First Time

### Good Coding Principles
1. **No duplicate code** unless there's a good reason
2. **Data-driven over code-driven** - events should be data tables, not 50 lines of copy-pasted functions
3. **Single responsibility** - each function does one thing
4. **Fail fast with clear errors** - check inputs, log problems
5. **Test before integrating** - verify small pieces work in console first

### Before Writing ANY Code:
1. **Check the docs/** folder for existing patterns
2. **Search `docs/dst-api/` for the API you need**
3. **Look at working examples** before inventing new approaches
4. **Test the smallest piece first** in DST console before building full features

### DST Modding Rules (CRITICAL)

#### GLOBAL Namespace (modmain.lua)
```lua
-- In modmain.lua, you MUST prefix game APIs with GLOBAL:
GLOBAL.SpawnPrefab("spider")     -- NOT SpawnPrefab()
GLOBAL.TheNet:Announce("Hi")     -- NOT TheNet
GLOBAL.AllPlayers                -- NOT AllPlayers
GLOBAL.TheWorld                  -- NOT TheWorld
GLOBAL.pcall(fn)                 -- NOT pcall()
```

#### Prefab Files (scripts/prefabs/*.lua)
```lua
-- Prefabs run in DIFFERENT environment - no GLOBAL available!
-- These work directly:
SpawnPrefab("item")
CreateEntity()
TheWorld.ismastersim
Asset("ANIM", "anim/file.zip")
Prefab("name", fn, assets)

-- To access modmain globals from prefabs:
if rawget(_G, "MysteryBoxEventManager") then
    _G.MysteryBoxEventManager:DoSomething()
end
```

#### Always Add At Top of Prefabs
```lua
require "prefabutil"
```

## Documentation Structure

All DST modding knowledge lives in `docs/`:
```
docs/
├── dst-api/
│   ├── README.md           # Quick reference index
│   ├── world-state.md      # Time, seasons, phase
│   ├── entities.md         # Prefabs, spawning, transforms
│   ├── components.md       # All component APIs
│   ├── events.md           # Event system, listeners
│   ├── networking.md       # Multiplayer, announcements
│   └── prefab-list.md      # All spawnable prefab names
├── patterns/
│   ├── multi-wave-event.md # How to do timed waves
│   ├── loot-tables.md      # Weighted random selection
│   ├── custom-prefab.md    # Creating new entities
│   └── quest-system.md     # Multi-step objectives
├── examples/
│   └── [code snippets]
└── external/
    └── links.md            # Links to wikis, forums, repos
```

## How To Use This System

### Adding a New Feature:
1. Check `docs/dst-api/` - does the API exist?
2. Check `docs/patterns/` - is there a template?
3. Check `docs/examples/` - working code?
4. If not found → Research → Document → Then implement

### When Researching:
- Add findings to appropriate `docs/` file
- Include working code examples
- Note gotchas and common errors
- Link to sources

## Code Organization

### Current Structure
Three mods live in this repo. `sync-to-dst.sh` copies them into the game.
```
DontStarveMod/                # MOD 1: Lookout Towers + Guide
├── modinfo.lua, modmain.lua  # towers, scout mode, teleport
├── guide_main.lua            # connects the guide to the running game
├── scripts/guide/            # tips, book, FAQ (see its README.md)
├── scripts/{prefabs,screens,widgets,components}/
├── fonts/                    # Maxwell's handwriting (made with tools/make_font.py)
├── tests/, docs/, tools/     # not shipped (the guide uses only the game's own pictures)
├── surajs-challenge/         # MOD 2: boxes, events, bosses, D&D master
│   ├── modinfo.lua, modmain.lua
│   └── scripts/surajs/       # director + event data
├── claude-live/              # MOD 3: updates while playing, chat questions, votes, orders
│   ├── modinfo.lua, modmain.lua, modworldgenmain.lua
│   └── scripts/live/         # patch (loader), server, client, actions, talk
└── live/                     # the helper the host runs: bridge.py, send.py (see its README.md)
```
`require` names are shared by all mods, so each mod keeps its own folder name (`guide/`, `surajs/`, `live/`).
Mods are independent: Claude Live finds the others through `LookoutGuide`, `SurajsChallenge` and `live_id` in modinfo.lua, and copes when they're off.

### Playing right now?
The host may be mid-game with the helper running. A push of `.lua` changes shows them a "Load the new version" button, so push only code that passes the tests.
To make something happen: `python3 live/send.py '{"do":"event","who":"host","id":"pig_party"}'` (orders in `claude-live/scripts/live/actions.lua`). The repo is public: never put player names in it.
The box and event console commands below belong to Suraj's Challenge.

## Testing Strategy

### Pre-Flight Checklist (Before Uploading):
1. **Syntax check all Lua files**: `luac -p filename.lua`
2. **Check log file location**: `~/Library/Application Support/Klei/DoNotStarveTogether/client_log.txt`
3. **Version bump**: Update modinfo.lua version

### Automatic tests (no game needed, run from the mod folder)
```bash
bash check_syntax.sh
lua5.1 tests/guide_validate.lua; lua5.1 tests/guide_ui_test.lua; lua5.1 tests/challenge_test.lua; lua5.1 tests/tower_test.lua; lua5.1 tests/playthrough.lua all
python3 tests/live_test.py        # updates, orders, votes: real helper and git, pretend game
```

### Testing Without Full Game Restart:
- Use console to test individual functions
- Reload mod with `c_reset()` (restarts to last save)
- Check client_log.txt for errors while game runs

### Quick Syntax Check Script:
```bash
# Run from mod directory
for f in *.lua scripts/**/*.lua; do luac -p "$f" && echo "OK: $f"; done
```

### Useful Console Commands:
```lua
-- Spawn boxes
c_spawn("mysterybox")
c_spawn("cursedbox")
c_spawn("goldenbox")

-- Event system (Suraj's Challenge)
print(SurajsChallenge:GetEventCount())
SurajsChallenge:TriggerEvent("miniboss_warning", ThePlayer)
SurajsChallenge:TriggerBoxEvent("cursed", ThePlayer)

-- Guide: forget every tip you've seen
GuideReset()

-- Time control
c_skip(480)  -- Skip 1 day
TheWorld:PushEvent("ms_setphase", "day")  -- Force dawn
```

## Future Goals

### Phase 1: Stability (Current)
- [ ] Fix daily event triggers
- [ ] Verify all 21 events work
- [ ] Document what we have

### Phase 2: Organization
- [ ] Build docs/ knowledge base
- [ ] Refactor modmain.lua into modules
- [ ] Create reusable event templates

### Phase 3: Goal-Oriented Gameplay
- [ ] Quest chains (multi-step objectives)
- [ ] Progression system (team levels)
- [ ] Win conditions (actual endings)
- [ ] Custom prefabs (new items, mobs)

### Phase 4: Custom Content
- [ ] Custom animations
- [ ] New bosses
- [ ] New weapons/items
- [ ] Custom sounds

## Research Priorities

When building docs/, focus on:
1. **Spawning & Positioning** - How to place things in world
2. **Combat System** - Health, damage, targeting
3. **Animation System** - How sprites work, state graphs
4. **Component Reference** - All built-in components
5. **Prefab Catalog** - Every spawnable thing

## External Resources

- DST Wiki: https://dontstarve.wiki.gg/
- Klei Forums Modding: https://forums.kleientertainment.com/forums/forum/79-dont-starve-together-mods-and-tools/
- DST Game Scripts: https://github.com/penguin0616/dst_gamescripts
- API Docs: https://dst-api-docs.fandom.com/

## Remember

1. **Check docs first** before writing code
2. **Small tests** before big features
3. **Document what you learn** for next time
4. **GLOBAL in modmain, direct in prefabs**
5. **Version bump** before every Workshop upload
