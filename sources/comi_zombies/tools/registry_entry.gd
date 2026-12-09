extends SceneTree
## A registry entry (mods/comi_zombies.json) for one Zombies package, run from the game project:
##   godot --headless --path <game> --script <this file> -- <package.pck> <url> <changelog> <out .json>
## Then merge the new version into the existing entry by hand (newest first) and run tools/registry.py build.
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var rel := WorkshopPublisher.release_entry(a[0], a[1], Time.get_date_string_from_system(true), a[2])
	if not rel.ok:
		print("ERR ", rel.errors); quit(1); return
	var extra := {"summary": "Wave survival on Spaceport and New Cassandra: perks, the Mystery Box, the Power Forge, squad bots, LAN co-op. Runs code.",
		"source": "https://github.com/Hm589158/CoMI-Mod-Registry/tree/main/sources/comi_zombies",
		"homepage": "https://github.com/Hm589158/CoMI-Mod-Registry/tree/main/sources/comi_zombies"}
	var m := WorkshopPublisher.merge_entry({}, rel.manifest, rel.release, extra)
	if not m.ok:
		print("ERR ", m.errors); quit(1); return
	var f := FileAccess.open(a[3], FileAccess.WRITE)
	f.store_string(JSON.stringify(m.entry, "\t") + "\n")
	f.close()
	print("ENTRY OK")
	quit(0)
