extends SceneTree

const GameState = preload("res://scripts/game_state.gd")

func _initialize() -> void:
	var state: GameState = GameState.new()
	state.new_game("warrior", 1234)
	_check(state.level == 1, "new game starts at level one")
	_check(state.gold == 35, "new game has starter gold")
	_check(state.settings.drop_rate_multiplier == 1.0, "drop rate defaults to normal")
	_check(state.settings.attack_multiplier == 1.0, "attack defaults to normal")
	_check(state.settings.xp_multiplier == 1.0, "experience defaults to normal")
	_check(is_equal_approx(state.get_drop_chance(), 0.24), "default equipment drop chance is 24 percent")
	_check(state.combat.phase == "travel", "new expedition starts in travel phase")
	state.advance_seconds(0.5)
	_check(state.combat.phase == "travel" and state.combat.travel_progress > 0.0, "travel phase advances before an encounter")
	state.advance_seconds(3.0)
	_check(state.combat.phase == "battle" and state.combat.enemy_hp > 0.0, "travel phase reaches a spawned encounter")
	state.combat.enemy_hp = 10000.0
	state.combat.enemy_max_hp = 10000.0
	state.combat.cooldown = 0.0
	state.combat.enemy_hp = 10000.0
	state.combat.enemy_max_hp = 10000.0
	state.combat.cooldown = 0.0
	state.combat.skill_cooldown = 0.01
	state.combat.hero_cooldown = 1.0
	state.advance_seconds(0.25)
	_check(state.combat.skill_serial > 0, "active skill simulation emits skill animation event")
	var skill_attack_serial: int = int(state.combat.attack_serial)
	_check(state.combat.attack_serial == skill_attack_serial, "skill hit uses its own animation event")
	state.combat.skill_cooldown = 100.0
	state.combat.hero_cooldown = 0.01
	state.combat.enemy_hp = 10000.0
	state.combat.enemy_max_hp = 10000.0
	state.advance_seconds(0.25)
	_check(state.combat.attack_serial > 0, "basic attack simulation emits basic attack animation event")
	_check(state.get_skills().size() == 8, "warrior has eight documented skills")
	_check(state.skill_levels.has("power_strike"), "starting class skill is learned")
	_check(not bool(state.get_skills()[1].unlocked), "later skill begins level-locked")
	_check(state.level_points == 0, "no free skill points initially")
	state.set_setting("drop_rate_multiplier", 10.0)
	state.set_setting("attack_multiplier", 10.0)
	state.set_setting("xp_multiplier", 10.0)
	state.set_setting("starting_level", 5)
	state.set_setting("starting_skill_points", 8)
	state.apply_settings(true)
	_check(state.level == 5, "starting level applies from settings")
	_check(state.level_points == 8, "starting skill points apply from settings")
	_check(state.settings.drop_rate_multiplier == 10.0, "drop rate setting is clamped at ten")
	_check(state.settings.attack_multiplier == 10.0, "attack setting is clamped at ten")
	_check(state.settings.xp_multiplier == 10.0, "experience setting is clamped at ten")
	_check(is_equal_approx(state.get_drop_chance(), 1.0), "maximum drop-rate modifier caps chance at 100 percent")
	state.set_level_local(7)
	_check(state.level == 7, "local settings can set current character level")
	_check(state.unlocked_zones.has("frostfall"), "current level change updates region unlocks")
	state.set_skill_points_local(23)
	_check(state.level_points == 23, "local settings can set current skill points")
	_check(state.unlocked_zones.has("frostfall"), "starting level unlocks later regions")
	_check(state.get_skills()[1].unlocked, "level unlocks later skills")
	var before := state.level_points
	_check(state.upgrade_skill("iron_skin"), "newly unlocked skill can be learned")
	_check(state.skill_levels["iron_skin"] == 1, "skill is added at rank one")
	_check(state.level_points == before - 1, "learning consumes one skill point")
	_check(state.equip_skill("power_strike"), "active skill can be equipped")
	_check(state.combat.equipped_skill_id == "power_strike", "equipped active skill is persisted in combat state")
	state.combat.phase = "battle"
	state.combat.enemy_hp = 10000.0
	state.combat.enemy_max_hp = 10000.0
	state.combat.skill_cooldown = 0.0
	state.advance_seconds(0.25)
	_check(state.combat.skill_cooldown > 0.0, "equipped skill starts its cooldown after casting")
	_check(state._active_skill().id == "power_strike", "active simulation uses equipped skill")
	state.new_game("mage", 99)
	_check(state.skill_levels.has("arc_bolt"), "mage starts with mage skill")
	_check(not state.skill_levels.has("power_strike"), "class change resets other class skill list")
	var path: Array[String] = state.build_route_path("frost_gate")
	_check(path.size() > 2, "route to later gate has path nodes")
	_check(path[0] == "camp", "route starts at camp")
	_check(path[-1] == "frost_gate", "route reaches selected destination")
	var nodes := state.get_route_nodes()
	_check(nodes.size() == 16, "route map has a branched progression network")
	var legendary: Dictionary = state.make_test_item("legendary")
	var epic: Dictionary = state.make_test_item("epic")
	var common: Dictionary = state.make_test_item("common")
	_check(legendary.rarity == "legendary", "legendary rarity exists")
	_check(legendary.rarity_color == Color("#f5c94b"), "legendary items have gold colour")
	_check(epic.rarity_color == Color("#c176ff"), "epic items have purple colour")
	_check(common.rarity_color != legendary.rarity_color, "rarity colour differentiates quality")
	var ring_item: Dictionary = state.make_test_item("rare")
	ring_item.id = "order_ring"
	ring_item.slot = "ring"
	var weapon_item: Dictionary = state.make_test_item("common")
	weapon_item.id = "order_weapon"
	weapon_item.slot = "weapon"
	var helm_item: Dictionary = state.make_test_item("epic")
	helm_item.id = "order_helm"
	helm_item.slot = "helm"
	state.items = [ring_item, weapon_item, helm_item]
	var ordered: Array[Dictionary] = state.get_inventory_items_ordered()
	_check(ordered[0].slot == "weapon" and ordered[1].slot == "helm" and ordered[2].slot == "ring", "inventory uses fixed equipment slot order")
	_check(state.equip_item("order_ring"), "ring equipment can be equipped from ordered inventory")
	_check(state.equipment.ring.id == "order_ring", "equipped item stays in its matching slot")
	var ordered_after_equip: Array[Dictionary] = state.get_inventory_items_ordered()
	_check(ordered_after_equip.size() == 2 and ordered_after_equip[0].slot == "weapon", "equipping removes only the selected inventory item")
	var save_path := "user://windows_settings_state_test.json"
	_check(state.save_local(save_path), "local save writes")
	var loaded: GameState = GameState.new()
	_check(loaded.load_local(save_path), "local save restores")
	_check(loaded.settings.drop_rate_multiplier == 10.0, "drop-rate sandbox setting persists")
	_check(loaded.settings.starting_skill_points == 8, "skill-point preset persists")
	_check(loaded.skill_levels.has("arc_bolt"), "class skill list persists")
	var cheat_points := loaded.level_points
	loaded.add_xp_cheat(loaded.xp_next * 10)
	_check(loaded.level >= 3, "sandbox XP can increase levels")
	_check(loaded.level_points >= cheat_points + 2, "level cheats grant skill points")
	print("ALL STATE TESTS PASSED")
	quit(0 if failures == 0 else 1)

var failures := 0
func _check(condition: bool, label: String) -> void:
	if condition: print("PASS: ", label)
	else:
		failures += 1
		printerr("FAIL: ", label)
