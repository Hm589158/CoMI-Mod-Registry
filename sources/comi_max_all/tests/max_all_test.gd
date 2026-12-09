extends SceneTree
## Max Everything (comi_max_all), in the game: installed from its package the way a player does
## (IMPORT, TRUST, applied in the session), then everything in the profile is at its maximum and
## the balances are 999999; spending tops them up again; the refill setting off stops that; turning
## the mod off keeps what it gave. The player's save is put back at the end.
## Copy this file to <game>/tools/ and run from the game's folder:
##   godot --headless --path . --script tools/max_all_test.gd -- --package=<comi_max_all-x.y.z.zip or mod folder>

const TestState = preload("res://tools/test_state.gd")
const DIR := "user://max_all_test"
const BALANCE := 999999
var failures := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok: failures += 1

func _init() -> void:
	await process_frame
	var pkg := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--package="): pkg = a.get_slice("=", 1)
	var state := TestState.new(self)
	state.reset_fixture()
	var mods = root.get_node("Mods")
	var p = root.get_node("Profile")
	var mgr: ModManager = mods.manager
	var user0 := mgr.user_dir
	var data0 := mgr.data_dir
	var auto0: bool = mods.auto_apply
	mods.auto_apply = false
	_rm(DIR)
	mgr.shutdown_all()
	mgr.user_dir = DIR + "/mods"
	mgr.data_dir = DIR + "/data"
	await mods.apply_changes()
	p.reset()
	check(p.level == 1 and p.gold < BALANCE and p.weapons.size() <= 2, "a fresh profile (level %d, %d gold)" % [p.level, p.gold])
	# ---- installed as a player does
	var r: Dictionary = mgr.import_mod(pkg)
	check(r.get("ok", false) and r.get("id") == "comi_max_all", "IMPORT %s: %s" % [pkg.get_file(), r.get("message", "")])
	await mods.apply_changes()
	check(not mgr.is_active("comi_max_all") and p.level == 1, "it runs code: nothing happens before it is trusted")
	mgr.set_trusted("comi_max_all", true)
	var s: Dictionary = await mods.apply_changes()
	check(mgr.is_active("comi_max_all") and "comi_max_all" in s.added, "trusted and applied in the session")
	# ---- everything at its maximum
	check(p.level == p.max_player_level() and p.exp == 0, "the highest level (%d)" % p.level)
	check(p.gold == BALANCE and p.crystal == BALANCE and p.obsidian == BALANCE, "999999 gold, crystals and obsidian (%d / %d / %d)" % [p.gold, p.crystal, p.obsidian])
	check(p.shop_weapons().all(func(id): return p.owned(id) and p.item_level(id) == p.MAX_LEVEL_ITEM), "every weapon bought, at max level (%d)" % p.shop_weapons().size())
	check(p.shop_avatars().all(func(id): return p.owned(id) and p.item_level(id) == p.MAX_LEVEL_ITEM), "every armour bought, at max level (%d)" % p.shop_avatars().size())
	check(DB.PROFESSIONS.keys().all(func(t): return p.has_profession(t) and int(p.professions[t].a) == p.MAX_LEVEL_PROF and int(p.professions[t].w) == p.MAX_LEVEL_PROF),
		"every hero, his armour and weapon at max (%d)" % DB.PROFESSIONS.size())
	check(DB.SKILLS.keys().all(func(t): return p.skill_level(t) == p.MAX_LEVEL_SKILL), "every skill at max (%d)" % DB.SKILLS.size())
	check(DB.PROPS.keys().all(func(t): return p.has_prop(t)), "every accessory (%d)" % DB.PROPS.size())
	var talents_max: bool = (p.TALENT_ORDER + p.EVOLVE_ORDER).all(func(t): return p.talent_level(t) == int(DB.TALENTS[t].MaxLevel))
	check(talents_max and p.bought_talent_points == p.MAX_BOUGHT_TALENT_POINTS, "every talent and EVOLVE at max, the extra talent points bought")
	check(p.slot_unlocked == [true, true, true] and p.skill_slots() == 2 and p.hero_set_state(0) == "own" and p.hero_set_state(1) == "own", "every slot open: weapons, second skill, both hero sets")
	check(p.buy("weapon_006") == "Already owned" or p.owned("weapon_006"), "the shop sees it owned")
	# ---- what the game reads back from the save
	p.load_data()
	check(p.level == p.max_player_level() and p.gold == BALANCE and p.item_level("weapon_006") == p.MAX_LEVEL_ITEM, "kept in the save")
	# ---- spending: topped up again
	check(p.reset_talents() == "" and p.crystal == BALANCE, "spending crystals (a talent reset) tops them up again")
	await mods.apply_changes()   # a reload maxes the talents again
	check((p.TALENT_ORDER as Array).all(func(t): return p.talent_level(t) == int(DB.TALENTS[t].MaxLevel)), "applied again: the talents are back at max")
	# ---- the setting off: no refill
	mgr.set_setting("comi_max_all", "refill", false)
	p.crystal = 100
	p._save_changed()
	check(p.crystal == 100, "refill off: the balance stays where spending left it")
	mgr.set_setting("comi_max_all", "refill", true)
	p._save_changed()
	check(p.crystal == BALANCE, "refill on again: back to 999999")
	# ---- turned off: what it gave stays
	mgr.set_enabled("comi_max_all", false)
	await mods.apply_changes()
	p.crystal = 100
	p._save_changed()
	check(not mgr.is_active("comi_max_all") and p.level == p.max_player_level() and p.item_level("weapon_006") == p.MAX_LEVEL_ITEM and p.crystal == 100,
		"turned off: everything it gave stays, no more refill")
	# ---- clean up
	mgr.shutdown_all()
	mgr.user_dir = user0
	mgr.data_dir = data0
	await mods.apply_changes()
	mods.auto_apply = auto0
	state.restore()
	_rm(DIR)
	print("MAX ALL TEST: %s (%d failures)" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(1 if failures else 0)

static func _rm(path: String) -> void:
	var d := DirAccess.open(path)
	if d == null: return
	d.include_hidden = true
	for f in d.get_files(): d.remove(f)
	for sub in d.get_directories(): _rm(path.path_join(sub))
	DirAccess.remove_absolute(path)
