# The guide

The narrator's tips, his book, the FAQ and the giants. All the words are plain tables in `entries/`; the rest of the code never needs touching to add one.

## Adding or changing a tip

```lua
E "butterfly" {                       -- id, normally the prefab name
    cat = "creature",                 -- chapter: basics creature boss nature food gear place handbook character
    quip = "Aw. So delicate.",        -- his voice, always shown
    good = "...", bad = "...",        -- the pop-up: one of each
    tip = "...",                      -- added when you examine the thing
    more = { { "Heading", "Text" } }, -- the rest of its page in the book
    see_also = { "flower" },
}
```

Optional fields:

| Field | Meaning |
|---|---|
| `see` | prefabs that trigger it (default: its own id) |
| `when = function(s)` | triggered by a situation instead (`Snapshot` in `guide_main.lua` lists what `s` holds) |
| `tile` | triggered by standing on that ground |
| `pri` | higher goes first; 90 and up interrupts |
| `party` | everybody hears about it when one player finds it |
| `secret` | the book hides it until it has happened to you |
| `again` | seconds before it may repeat |
| `book` | book only, never pops up |
| `rumour`, `sketch` | giants: what the book says before you meet them, and which drawing |

Anything without an entry still gets a small page built from the game's own numbers, once it is held or examined.

## Files

- `db.lua` loads the entries, `brain.lua` decides what to say when, `page.lua` lays out cards and pages, `facts.lua` reads the game's numbers
- `/guide_main.lua` connects it to the running game
- `/scripts/widgets/guidecard.lua` is the pop-up, `/scripts/screens/guidescreen.lua` the book
- `/art` draws the pictures: `node art/make_art.js <tmp> && python3 art/pack.py <tmp> images`

## Checks (need `lua5.1` and a copy of the game's scripts in `DST_SCRIPTS`)

```bash
lua5.1 tests/guide_validate.lua       # every id, prefab and recipe exists; cards are short enough
lua5.1 tests/guide_ui_test.lua        # draws every card and page with the game's widget code
lua5.1 tests/playthrough.lua all      # a pretend 35-day game: tips per day (all, calm or rare)
lua5.1 tests/challenge_test.lua       # every event and box in Suraj's Challenge
```

In the game's console, `GuideReset()` forgets every tip you've seen.
