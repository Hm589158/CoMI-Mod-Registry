extends RefCounted
## Max Everything: unlocks everything in the player's profile and takes it to its maximum, as soon as
## the mod loads (and again when other mods bring new items):
##   - every shop weapon and armour, bought, at max level (Profile.MAX_LEVEL_ITEM)
##   - every hero (profession), its armour and weapon at max (MAX_LEVEL_PROF)
##   - every skill at max (MAX_LEVEL_SKILL), every accessory (props)
##   - every talent and EVOLVE entry at its MaxLevel, the 8 extra talent points bought
##   - the three weapon slots, the second skill slot and the second hero set open
##   - the highest player level the game has
##   - gold, crystals and obsidian at 999999 (never lowered), topped up again after spending while
##     the "refill" setting is on
## It changes only the player's profile, through the game's own save. Turning the mod off or
## removing it keeps what it gave (like any purchase); it only stops topping the balances up.

const BALANCE := 999999

var ctx: ModContext
var _busy := false

func _mod_init(c: ModContext) -> void:
	ctx = c
	c.on("profile.changed", func(_p): if bool(c.setting("refill")): top_up())
	c.on("mods.applied", func(_p): max_all())   # items of mods loaded after this one

func _mod_ready() -> void:
	var n := max_all()
	ctx.logger.info("maxed: %s" % str(n))

## Everything at its maximum. Returns how many entries of each kind it touched.
func max_all() -> Dictionary:
	if _busy: return {}
	_busy = true
	var p := Profile
	var n := {"weapons": 0, "armour": 0, "heroes": 0, "skills": 0, "accessories": 0, "talents": 0}
	for id in p.shop_weapons():
		p.weapons[id] = p.MAX_LEVEL_ITEM
		n.weapons += 1
	for id in p.shop_avatars():
		p.avatars[id] = p.MAX_LEVEL_ITEM
		n.armour += 1
	for t in DB.PROFESSIONS:
		p.professions[t] = {"a": p.MAX_LEVEL_PROF, "w": p.MAX_LEVEL_PROF}
		n.heroes += 1
	for t in DB.SKILLS:
		p.skills[t] = p.MAX_LEVEL_SKILL
		n.skills += 1
	for t in DB.PROPS:
		p.props[t] = 1
		n.accessories += 1
	for t in p.TALENT_ORDER:
		if DB.TALENTS.has(t):
			p.talents[t] = int(DB.TALENTS[t].get("MaxLevel", 0))
			n.talents += 1
	for t in p.EVOLVE_ORDER:
		if DB.TALENTS.has(t):
			p.evolve[t] = int(DB.TALENTS[t].get("MaxLevel", 0))
			n.talents += 1
	p.bought_talent_points = p.MAX_BOUGHT_TALENT_POINTS
	p.slot_unlocked = [true, true, true]
	p.skill_slot2 = true
	p.hero_set2 = true
	p.level = p.max_player_level()
	p.exp = 0
	_fill(p)
	p._save_changed()
	_busy = false
	return n

## Gold, crystals and obsidian back to 999999 when spending took them below it.
func top_up() -> void:
	if _busy: return
	var p := Profile
	if p.gold >= BALANCE and p.crystal >= BALANCE and p.obsidian >= BALANCE: return
	_busy = true
	_fill(p)
	p._save_changed()
	_busy = false

static func _fill(p) -> void:
	p.gold = maxi(p.gold, BALANCE)
	p.crystal = maxi(p.crystal, BALANCE)
	p.obsidian = maxi(p.obsidian, BALANCE)
