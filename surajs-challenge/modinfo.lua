name = "[LOCAL] Suraj's Challenge DEV"
description = [[For survivors who find Don't Starve too relaxing.

Mystery, golden and cursed boxes. Daily, weekly and seasonal events. Boss ambushes with real warnings and real loot. And Maxwell, running the table and enjoying it far too much.

Not for beginners. That is the point.]]
author = "DEV"
version = "DEV-1.0.1"

api_version = 10
dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
all_clients_require_mod = true
client_only_mod = false
live_id = "challenge" -- Claude Live may update this mod while playing

configuration_options = {
    {
        name = "daily_events", label = "Daily events",
        hover = "Something happens at every dawn. It may be a gift. It may be hounds.",
        options = { {description = "On", data = true}, {description = "Off", data = false} },
        default = true,
    },
    {
        name = "master", label = "The Master's commentary",
        hover = "Maxwell and Charlie comment on your misfortune.",
        options = { {description = "On", data = true}, {description = "Off", data = false} },
        default = true,
    },
}
