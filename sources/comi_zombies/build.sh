#!/usr/bin/env bash
# Builds the Zombies package (.pck) from this folder with the game's own exporter:
#   sources/comi_zombies/build.sh <path to a clone of Hm589158/CoMi> [godot binary]
# Copies mod/ into the game as res://mods/comi_zombies (removed again at the end), imports it, exports
# packages/comi_zombies-<version>.pck in this registry and prints its size and SHA-256.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
GAME=$(cd "$1" && pwd)
GODOT=${2:-godot}
REG=$(cd "$HERE/../.." && pwd)
VER=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['version'])" "$HERE/mod/mod.json")
DEST="$GAME/mods/comi_zombies"
if [ -e "$DEST" ]; then echo "$DEST already exists: remove it first"; exit 1; fi
trap 'rm -rf "$DEST"' EXIT
mkdir -p "$GAME/mods" && cp -a "$HERE/mod" "$DEST"
"$GODOT" --headless --path "$GAME" --import > /dev/null 2>&1 || true
OUT="$REG/packages/comi_zombies-$VER.pck"
"$GODOT" --headless --path "$GAME" --script tools/export_mod.gd -- comi_zombies "$OUT" 2>&1 | grep -v "^Unicode parsing"
echo "size $(stat -c %s "$OUT")  sha256 $(sha256sum "$OUT" | cut -d' ' -f1)"
