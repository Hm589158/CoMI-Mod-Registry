# Zombies Survival (comi_zombies): source

The official Zombies mode of CoMI. Players install it from the in-game Workshop (MAP > MODS >
WORKSHOP); the game asks them to trust it first, because it runs code. It was built into the game's
former Extended edition. Since version 1.0.1 it lives here, outside the game's repository
([Hm589158/CoMi](https://github.com/Hm589158/CoMi)).

It needs the game's built-in support for the mode, which the game keeps for any installed copy:
- the "modes" registry and `GameModes`;
- the lobby card;
- the HUD layer;
- LAN co-op rooms;
- `Profile.zombie_best` / `zombie_overlord`.

## Layout

| Folder | What |
| --- | --- |
| `mod/` | The mod itself (what goes in `res://mods/comi_zombies/`): scripts, shaders, maps (layouts, navmeshes), models, textures, animations, `mod.json`. |
| `tests/` | Its tests and probes, written for the game's `tools/` folder. |
| `tools/` | How its assets were made: `blender/` (zombie skins, props, OVERLORD parts), `zombies/` (rig and animation export / build, preview); `registry_entry.gd` writes a registry entry for a package. |
| `build.sh` | Builds `packages/comi_zombies-<version>.pck` with the game's exporter. |

## Work on it

1. Clone the game: `git clone https://github.com/Hm589158/CoMi`.
2. Copy `mod/` to `<game>/mods/comi_zombies/`, and `tests/*` (and `tools/zombies/` if you need it)
   to `<game>/tools/`. Do not commit them to the game's repository.
3. Import with `godot --headless --path <game> --import`, then play or run the tests from `<game>`:

```
godot --headless --path . --script tools/zombies_test.gd               # G25: Zombies on Map011 — rounds, AI, spawn holes/clearance, stuck moves, points, barriers, game over; an installed copy plays in Classic (no edition gate since 1.0.1)
godot --headless --path . --script tools/zombies_z2_test.gd            # G25 Z2: wall buys/ammo/reserve, perks, Second Wind, Mystery Box, Power Forge, power-ups, regen
godot --headless --path . --script tools/zombies_z3_test.gd            # G25 Z3: zombie kinds (sprinter, exploder, brute, boss): curves, stats, blasts/chains, boss charge/slam/HUD bar; Z3d rise spots (near zones, walk length, on the floor, not pushed); Z3e last few run + HUD marks, camera self-fade, headshot head pop; Z3f started through the loading screen (built disabled): pool start, stations on the floor
godot --headless --path . --script tools/zombies_z4_test.gd            # G25 Z4 squad bots: lobby squad size, bots by the player with the start kit, scaling (count/health/up at once), nearest-member targeting, bots fight for their own points, down/revive (bot and player), no respawn screen, HUD down/revive/OUT, bleed-out + back next round, bots shop (own points, reachable perks, no gun ping-pong, barriers, Titan), box only for its buyer, Max Ammo for all, game over when nobody stands, Z5: drained energy gun is dry, bots buy the 2nd Forge tier
godot --headless --path . --script tools/zombies_z5_test.gd            # G25 Z5: zombies navmesh reaches the Forge room (zombies come in), knife through the Forge, 2nd tier (10000, x3.2, crimson camo, banner), then the 3rd offered (ASCEND, 20000), tier-coloured bullets/tracer/knife hits, energy guns' finite charge reserve (recharge drains it, EMPTY on HUD, Max Ammo, Forge, endless outside Zombies), no perk cap
godot --headless --path . --script tools/zombies_z6_test.gd            # G25 Z6: claw flat at 95 from round 8 (3 hits down), no zombie hit over 80% of health (boss claw/charge), boss claw at full health leaves the player up, bot knife only when it kills in 2 swings / Insta-Kill / all guns dry, bots save 5500 for the Forge from round 5 (no perks/box/wall gun), then spend again
godot --headless --path . --script tools/zombies_z7_test.gd            # G25 Z7: Mystery Box moves among its start-zone spots, doors shut or open (Z8; announces + HUD mark), Zombies damage table (ZDPS / bench rate: bazooka x8.3, a real rocket, TTK at rounds 10/15 upgraded), Second Wind revives x2, bots: own open posts apart, no walking to the player, look round, eased stick, strafe + keep range in a fight
godot --headless --path . --script tools/zombies_z3c_test.gd           # G25 Z3c: boss health by squad (x0.6 solo, +0.25 a mate), every weapon of the run loaded before round 1 (first take < 60 ms), a bot holds its launcher inside 5.5 m and shoots the other gun
godot --headless --path . --script tools/zombies_z8_test.gd            # G25 Z8: Mystery Box spots all in the start zone (a spot behind a barrier left out, moves with every door shut), Forge 3rd tier ASCENDED (5000/10000/20000, x4.8, ascend_camo finish, embers, gold shots, HUD gift banner), gifts by kind: CHAIN SPARK, FROSTBITE (boss less, thaws), DRAGONFIRE burn, DEADEYE headshot (boss x2), SHOCKWAVE (x1.75 blast, spares the shooter), BLOODLUST heal
godot --headless --path . --script tools/zombies_z9_test.gd            # G25 Z9 THE OVERLORD (round 20 final boss): the crimson Engi body (Blender parts on its bones, skin), round 20 (no BEHEMOTH, half the horde, rises after 6 s), x6 BEHEMOTH health, immune rising/changing phase, not killed by Insta-Kill/Nuke, flies, 3 phases and every attack (bolts, dive, fans, meteors, summon, laser, rings jumped), Z10: x2.5 and hunches under a low ceiling, slam camera shake, 7-blast death fall; its fall: run goes on to 21/40, slayer saved; next run 30000 points + every perk kept on going down (but Second Wind), LAN champ (protocol 6)
godot --headless --path . --script tools/modding_modes_saves_test.gd   # Modding M6-M8: Zombies = built-in mod comi_zombies (modes registry, availability without an edition gate, LAN modes), its progress store (never lowered, restores the profile), parking of a missing mod's items/slots and their return, player.cfg save_version 2 + .bak1, LAN fingerprint/protocol 7, dependencies/optional/conflict/cycle/game and API versions/load_before/player order on real mod folders
godot --headless --path . --script tools/net_zombies_test.gd          # N2 LAN Zombies co-op, two processes (starts tools/net_zombies_peer.gd): Extended-only room, one squad (+bots to 4), host's zombie pool, round 1 on both, peer's kill paid by the host, perk/wall gun/door bought through the host, down + revived by the host's player, game over + results for both, back to the room
godot --headless --path . --fixed-fps 60 --script tools/zombies_playtest.gd -- rounds=16 minutes=40 [squad=4] [seed=1] [trace=10]   # G25 Z6 Zombies autoplay: bots drive the player too; per round downs/revives/points, buys, stuck zombies/fighters, slow rounds, real-time hitches, engine errors
godot --headless --path . --script tools/zombies_perf_probe.gd -- [squad=4] [secs=20] [low] [off=rig|zai|bots|sep|hud] [weapons]   # G25 Z3c Zombies CPU probe (a measurement): full pool at round 14, process/physics ms mean/p95, one part off; `weapons`: cold/warm weapon take times
godot --headless --path . --fixed-fps 60 --script tools/zombies_weapon_bench.gd -- [ids=weapon_001,weapon_005] [seconds=12]   # G25 Z7 weapon bench: each weapon 12 s at a standing zombie; raw / Zombies damage a second vs the ZDPS target (rebuild RAW_DPS after changing a weapon)
xvfb-run -a -s '-screen 0 2576x1189x24' godot --path . --rendering-driver vulkan --resolution 2576x1189 --script tools/zombies_z8_shots.gd -- ar log/QA_xx/   # G25 Z8 pictures: the box moved with every door shut, the rebuilt Power Forge (front, three-quarter), ASCEND prompt, ascending, the burst, an Ascended gun in hand + gift banner, frost/fire/spark on zombies
xvfb-run -a -s '-screen 0 2576x1189x24' godot --path . --rendering-driver vulkan --resolution 2576x1189 --script tools/zombies_z9_shots.gd -- ar log/QA_xx/   # G25 Z9 pictures: round 20 banner, THE OVERLORD rising, phase 1 bolts, phase 2 meteors, phase 3 laser and rings, slain (the run goes on), the next run's 30000 + every perk
xvfb-run -a -s '-screen 0 2576x1189x24' godot --path . --rendering-driver vulkan --resolution 2576x1189 --script tools/net_shots.gd -- ar log/QA_xx/   # N1 LAN screen pictures: rooms found, join by IP, host's room, a teammate in the match (add zombies / koh / bomb / heroes for that mode's room and match)
```

A copy in `res://mods/` is a built-in mod: the game shows the mode as soon as the mod is there.

## Release a new version

1. Raise `version` in `mod/mod.json` and test it as above.
2. Remove the copy from `<game>/mods/`, then run `sources/comi_zombies/build.sh <game>`. It prints the package's size and SHA-256.
3. From this repository's root, write the version's entry with
   `godot --headless --path <game> --script "$PWD/sources/comi_zombies/tools/registry_entry.gd" -- "$PWD/packages/comi_zombies-<version>.pck" https://raw.githubusercontent.com/Hm589158/CoMI-Mod-Registry/main/packages/comi_zombies-<version>.pck "<changelog>" /tmp/entry.json`.
   Add its version to `mods/comi_zombies.json`, newest first.
4. Run `python3 tools/registry.py build` and `check`, and open a pull request. CI checks the package with the game's validator.

## Rights

- **Code and the models made for the port** (the props, the OVERLORD parts): the CoMI project owner. No licence chosen yet.
- **The zombie and OVERLORD skins** are derived from the original game's art. Their rights belong to its holders.
- See `sdk/LICENSING.md` in the game's repository.
