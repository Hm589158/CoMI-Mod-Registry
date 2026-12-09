# Max Everything (comi_max_all): source

An official, opt-in Workshop mod. It replaces the developer mode that the game used to have in its
settings. Once trusted and applied (no restart), it writes to the player's profile:

- every shop weapon and armour, bought, at max level;
- every hero, with his armour and weapon at max level;
- every skill at max level, and every accessory;
- every talent and EVOLVE entry at max level, and the 8 extra talent points bought;
- the three weapon slots, the second skill slot and the second hero set, open;
- the highest player level the game has;
- 999999 gold, crystals and obsidian (never lowered). The balances are topped up again after spending
  while the **refill** setting is on, which is the default. Turn it off in the Mod Manager.

It runs again whenever mods are applied, so items of mods installed later are maxed too. Turning it off
or removing it keeps everything it gave, like a purchase; only the top-up stops. It is `"network":
"client"`: LAN players do not need it.

## Layout

| Folder | What |
| --- | --- |
| `mod/` | The mod (`mod.json`, `main.gd`), as it goes in the package. |
| `tests/max_all_test.gd` | Its test, written for the game's `tools/` folder. |

## Test

From a clone of the game ([Hm589158/CoMi](https://github.com/Hm589158/CoMi)). Copy `tests/max_all_test.gd`
to `<game>/tools/` and do not commit it there. Then run:

```
godot --headless --path . --script tools/max_all_test.gd -- --package=<registry>/packages/comi_max_all-1.0.0.zip
```

The test installs the package as a player does: import, trust, then apply. It checks every maximum
above and the save. It also checks the top-up after spending, that refill off stops it, and that
turning the mod off keeps everything.

## Release a new version

Change `mod/mod.json` (`version`), copy `mod/` to `<game>/sdk/mods/comi_max_all`, then from the game's
folder run:

```
godot --headless --path sdk --script tools/mod_cli.gd -- publish mods/comi_max_all --format=zip \
  --url=https://raw.githubusercontent.com/Hm589158/CoMI-Mod-Registry/main/packages/comi_max_all-<version>.zip \
  --registry=<registry> --copy-to=<registry>/packages --changelog="What changed"
```

Remove `sdk/mods/comi_max_all` again. Then run `python3 tools/registry.py build` in the registry and open
a pull request.
