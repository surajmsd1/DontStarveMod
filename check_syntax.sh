#!/bin/bash
# Checks all the mods before testing or uploading. Run from the mod folder: ./check_syntax.sh
# Uses luac 5.1 when it is installed (the game runs Lua 5.1).
LUAC=$(command -v luac5.1 || command -v luac)
errors=0
while IFS= read -r f; do
    "$LUAC" -p "$f" || errors=$((errors + 1))
done < <(find . -name '*.lua' -not -path './.git/*')

if [ $errors -eq 0 ]; then echo "=== All Lua files OK ==="; else echo "=== $errors file(s) have errors ==="; exit 1; fi
