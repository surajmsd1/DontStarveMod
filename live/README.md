# Claude Live

Change the mods while you play, talk to Maxwell in chat, and let Claude make things happen in the world.
Two parts: the mod `claude-live/` (everyone needs it) and the helper `live/bridge.py` (only the host runs it).

**Status: tested against a pretend game, never yet in the real one.** Back up your save before the first try.

## First try (about 5 minutes, alone)
1. `./sync-to-dst.sh`, then start the game and enable **Claude Live** next to the other two mods.
2. In a terminal in this folder: `python3 live/bridge.py`. Leave it open.
3. Host a world. The terminal should say `World connected` (and `Caves connected`).
4. In the game's chat: `claude, what should I do?`
5. In the terminal, type: `give everyone some meatballs`
6. Push a change to the branch. A button **Load the new version** appears at the top of your screen.

## Friends
Friends need the same mods **installed once**. The game downloads mods by itself only from the Steam Workshop, so either upload them (unlisted works)
or hand friends a copy of the folders. After that, updates reach them through the game, and they only see a loading screen.
Several Workshop mods can be chained: the game offers to enable whatever `mod_dependencies` in modinfo.lua lists, and friends joining
get every mod the server uses. See `docs/patterns/live-update.md`.

## What an update can and can't carry
- Can: every `.lua` file of the mods with a `live_id` in modinfo.lua.
- Can't: pictures, animations, fonts, `modinfo.lua`, and Claude Live's own loader. The helper lists those; they need a normal install.

If an update has a typo, it's refused and nobody notices. If it crashes at start, the server stops before saving and the next start uses the last good version.
If a bug only shows later, push the fix, or take the change back and push that.

## In the game
| Say in chat | What happens |
|---|---|
| `claude, how do I beat the deerclops?` | A short answer, one line at a time |
| `hey claude, revive Wes` | It happens, for a price |
| `claude, I'm bored` | Something happens, or a vote |
| `claude, update` | Host only: same as the button |
| `yes` / `no` | Your vote, while one is running |

Every 20 days (a mod option) he offers to do something, and the majority decides. `maxwell` works as well as `claude`.
Without the helper, answers come from the guide's own notes and votes start a random event.

## Whose Claude is it?
- The helper uses the `claude` program on the host's computer, signed in as the host. Those answers count against the host's plan.
- A personal plan is for its owner, so **only the host's questions** go to Claude that way. Friends get answers from the guide's notes.
- With `ANTHROPIC_API_KEY` set before starting the helper, Claude answers everyone and the key is billed.
- What is sent: the question, the names and state of the players (health, pockets, enemies near), and matching guide notes.
- It runs in an empty folder with web search as its only tool. `--no-claude` turns it off, `--max-answers` limits it.

## Orders from the Claude chat
`python3 live/send.py '{"do":"revive","who":"ghosts"}'` commits one line to `live/queue.jsonl` and pushes; the game acts within about 20 seconds.
The repository is public, so orders never contain names: `everyone`, `ghosts` or `host`. All possible orders: `claude-live/scripts/live/actions.lua`.

## Safety, plainly
- **Whoever can push to this branch can run code in the game of everyone on the server.** That's what makes it work. Keep push access to yourself, and tell friends.
- The helper only listens on your own computer and refuses requests from web pages.
- What Claude does on a player's request is limited: no giants, few items, one favour every 4 minutes, never code.
