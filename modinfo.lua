-- Lookout Towers + Guide, for Don't Starve Together

name = "[LOCAL] Lookout Towers + Guide DEV"
version = "DEV-5.2.1"
description = "LOCAL COPY - synced from the dev folder.\n\n"
    .. "A mischievous narrator explains the world as you meet it: what's good about a thing, what it can do to you, and what to do about it. "
    .. "Examine anything for more, or open his book (G) for the full encyclopedia, a FAQ, farm layouts, Pearl's list and the giants.\n\n"
    .. "Lookout Towers: left-click to scout, right-click to travel between towers you've found."
author = "DEV"

api_version = 10
dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
all_clients_require_mod = true
client_only_mod = false
live_id = "guide" -- Claude Live may update this mod while playing

-- Icon (placeholder borrowed from another mod)
icon_atlas = "modicon.xml"
icon = "modicon.tex"

local keys = {}
local letters = "BFGHJKLNOPRTUVXYZ"
for i = 1, #letters do
    keys[i] = { description = letters:sub(i, i), data = letters:lower():byte(i) }
end

configuration_options = {
    { name = "guide_enabled", label = "Tips", hover = "The narrator's pop-ups and his book", default = true,
      options = { { description = "On", data = true }, { description = "Off", data = false } } },
    { name = "guide_pace", label = "How chatty", hover = "How long he waits between tips. Warnings always come at once.", default = "all",
      options = { { description = "Everything", data = "all", hover = "One after another" }, { description = "Calm", data = "calm", hover = "A breather between tips" }, { description = "Rare", data = "rare", hover = "Less than one a minute" } } },
    { name = "guide_talk", label = "How much he says", hover = "He always says one line at a time. This is how many lines follow.", default = "more",
      options = { { description = "Short", data = "short", hover = "The joke, the good and the bad" }, { description = "More", data = "more", hover = "Then what to do, and a story or a trick" } } },
    { name = "guide_font", label = "Handwriting", hover = "Off: the game's own speech font", default = true,
      options = { { description = "On", data = true }, { description = "Off", data = false } } },
    { name = "guide_key", label = "Book key", hover = "Opens the book, or the page of the tip on screen", default = 103, options = keys },
    { name = "guide_side", label = "Tips appear", default = "left",
      options = { { description = "Top left", data = "left" }, { description = "Top right", data = "right" } } },
    { name = "guide_remember", label = "Remember what I've seen", hover = "Off: every tip comes again each time you join", default = true,
      options = { { description = "Yes", data = true }, { description = "No", data = false } } },
}
