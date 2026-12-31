name = "[LOCAL] Claude Live DEV"
version = "DEV-0.1.0"
description = [[Lets the host change the other mods while you play, and lets everyone talk to Maxwell in chat ("claude, what do I do?").

When the host sends an update, everybody's game reloads the same world with the new version. Nobody leaves the server.

FRIENDS: this means the host's game can send new mod code to yours while you're on their server. Only join hosts you trust.]]
author = "DEV"

api_version = 10
dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
all_clients_require_mod = true
client_only_mod = false
priority = 100000 -- loads before every other mod, so it can hand them their newer files
live_id = "live"

local onoff = { { description = "On", data = true }, { description = "Off", data = false } }
configuration_options = {
    { name = "who_acts", label = "Who can ask for things", hover = "Questions are always for everyone. This is about favours, revivals and mischief.", default = "everyone",
      options = { { description = "Everyone", data = "everyone" }, { description = "Admins", data = "admins" } } },
    { name = "gm_days", label = "Game master votes", hover = "Every so many days he offers to do something, and you vote on it", default = 20,
      options = { { description = "Never", data = 0 }, { description = "Every 5 days", data = 5 }, { description = "Every 10 days", data = 10 }, { description = "Every 20 days", data = 20 } } },
    { name = "auto_update", label = "Update without asking", hover = "Off: the host gets a button. On: updates load after a 10 second warning.", default = false, options = onoff },
    { name = "port", label = "Helper port", hover = "Must match live/bridge.py on the host's computer", default = 8787,
      options = { { description = "8787", data = 8787 }, { description = "8788", data = 8788 }, { description = "18787", data = 18787 } } },
}
