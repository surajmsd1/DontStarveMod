# Replacing mod code while everyone stays connected

Used by `claude-live/`. Read from the game's scripts (build of Nov 2024); not yet confirmed in the running game.

## Reloading keeps players connected
`TheWorld:PushEvent("ms_save")`, wait a few seconds, `TheNet:SendWorldRollbackRequestToServer(0)` (what `c_reset()` does). Every program, clients too,
throws away its Lua state and loads all mods again from their files. Nobody disconnects.

## One function loads every Lua file
`require`, `loadfile` (prefabs) and `modimport`, `modmain.lua` all end in the global `kleiloadlua(filename)`, with names like `../mods/<folder>/scripts/x.lua`.
It returns a function, an error string, or nil. Replace it once and any mod file, also a new one, can come from memory (`scripts/live/patch.lua`).
- It must happen before the other mods load: high `priority` in modinfo.lua, in `modworldgenmain.lua` (runs right before that mod's `modmain.lua`).
- Skip it in the front end and during world generation.
- A mod whose modmain fails is switched off and its buildings vanish on the next save. So stop the server when that happens.

## Moving files
- `TheSim:QueryServer(url, fn, "POST", body)` reaches only `127.0.0.1` / `localhost` since 2025, and is cut after about 10 seconds. If nothing listens, `fn` may never run: keep your own timer.
- Server to client: `SendModRPCToClient` in pieces of about 900 characters. `TheSim:ZipAndEncodeString` makes them smaller.
- Main world and caves are separate programs with separate storage. Both must have the update before the reload.
- The game's `json.decode` turns strings into Lua strings: send plain UTF-8, never `\u....`. Use `json.encode_compliant` for text another program reads.

## Chaining mods
```lua
mod_dependencies = { { workshop = "workshop-1234567890", ["Local Folder Name"] = true } }
```
The host is asked to enable what is listed, and Workshop mods are subscribed automatically. Not for client-only mods. If nothing listed exists, the mod is disabled as broken,
so add this only once the mods are on the Workshop. Local mods are never sent to friends.
