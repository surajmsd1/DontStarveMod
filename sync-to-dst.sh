#!/bin/bash
# Copies both mods into the game's mods folder. Run after making changes.
#   Lookout Towers + Guide  <- this folder
#   Suraj's Challenge       <- surajs-challenge/

SRC="/Users/surajkopparam/IdeaProjects/DontStarveMod/DontStarveMod"
MODS="/Users/surajkopparam/Library/Application Support/Steam/steamapps/common/Don't Starve Together/dontstarve_steam.app/Contents/mods"

sync_mod() { # from, to: only what the game needs
    echo "=== $(basename "$2") ==="
    mkdir -p "$2"
    rsync -a --delete \
        --exclude='.*' \
        --include='/modinfo.lua' --include='/modmain.lua' --include='/guide_main.lua' \
        --include='/scripts/***' --include='/images/***' --include='/anim/***' \
        --include='/modicon.tex' --include='/modicon.xml' \
        --exclude='*' \
        "$1/" "$2/"
    find "$2" -type f -name "*.lua" -exec touch {} \;   # makes the game notice the change
}

sync_mod "$SRC" "$MODS/MetaChests - Dev"
sync_mod "$SRC/surajs-challenge" "$MODS/Surajs Challenge - Dev"

echo "Done at $(date). In the DST console: c_reset() to reload."
echo "New mod or new pictures? Restart the game and enable the mod in the Mods menu."
