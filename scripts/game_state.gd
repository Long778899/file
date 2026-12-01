extends RefCounted
class_name GameState

const CLASS_DATA := {
	"warrior": {"name": "铁卫", "latin": "WARRIOR", "hp": 159, "attack": 13, "defense": 8, "speed": 0.92, "portrait": "warrior_avatar.png"},
	"mage": {"name": "秘术师", "latin": "MAGE", "hp": 104, "attack": 18, "defense": 3, "speed": 0.86, "portrait": "mage_avatar.png"},
	"hunter": {"name": "游侠", "latin": "HUNTER", "hp": 121, "attack": 15, "defense": 5, "speed": 1.17, "portrait": "hunter_avatar.png"},
	"monk": {"name": "行者", "latin": "MONK", "hp": 137, "attack": 14, "defense": 6, "speed": 1.06, "portrait": "monk_avatar.png"},
}

const SKILL_DATA := {
	"warrior": [
		{"id":"power_strike","name":"断钢斩","type":"active","description":"重刃劈落，对当前敌人造成高额伤害。","multiplier":2.15,"cooldown":7.2,"icon":"BrokenSword.png"},
		{"id":"iron_skin","name":"铁壁心法","type":"passive","description":"护甲提高，降低敌人的每次攻击。","multiplier":0.16,"cooldown":0.0,"icon":"icon_bg_helm.png"},
		{"id":"whirlwind","name":"旋风斩","type":"active","description":"旋身扫击，对敌人造成范围型伤害。","multiplier":1.75,"cooldown":9.0,"icon":"Skill_FireRing.png"},
		{"id":"battle_focus","name":"战意专注","type":"passive","description":"持续作战提升攻击速度。","multiplier":0.08,"cooldown":0.0,"icon":"Skill_LightningStrike.png"},
		{"id":"shield_bash","name":"盾击","type":"active","description":"盾牌猛击并短暂削弱来袭伤害。","multiplier":1.45,"cooldown":8.4,"icon":"icon_bg_chest.png"},
		{"id":"execution","name":"终结技","type":"active","description":"敌人生命较低时造成额外斩杀伤害。","multiplier":2.65,"cooldown":13.0,"icon":"Skill_Healing.png"},
		{"id":"unyielding","name":"不屈","type":"passive","description":"生命上限提高，危急时仍能坚持。","multiplier":0.12,"cooldown":0.0,"icon":"slot_bg_rare.png"},
		{"id":"earthshatter","name":"裂地重击","type":"active","description":"重击地面，造成巨额单体伤害。","multiplier":3.3,"cooldown":18.0,"icon":"volcano_demon_lord_icon.png"},
	],
	"mage": [
		{"id":"arc_bolt","name":"奥术飞弹","type":"active","description":"发射奥术能量，对目标造成法术伤害。","multiplier":2.75,"cooldown":6.0,"icon":"Skill_LightningStrike.png"},
		{"id":"mana_well","name":"秘能之源","type":"passive","description":"提高法术强度与技能循环速度。","multiplier":0.12,"cooldown":0.0,"icon":"Skill_Healing.png"},
		{"id":"frost_nova","name":"寒霜新星","type":"active","description":"释放寒霜冲击并压制敌人。","multiplier":2.0,"cooldown":9.2,"icon":"Skill_FireRing.png"},
		{"id":"arcane_burst","name":"奥术爆裂","type":"active","description":"聚集能量后引发爆裂伤害。","multiplier":3.15,"cooldown":14.0,"icon":"Skill_LightningStrike.png"},
		{"id":"mirror_guard","name":"镜像护盾","type":"passive","description":"法术护盾降低受到的伤害。","multiplier":0.14,"cooldown":0.0,"icon":"slot_bg_uncommon.png"},
		{"id":"fire_ring","name":"焰环","type":"active","description":"召唤环形烈焰灼烧周围敌人。","multiplier":2.2,"cooldown":10.5,"icon":"Skill_FireRing.png"},
		{"id":"starfall","name":"星落","type":"active","description":"从高空召下一道强力星火。","multiplier":3.55,"cooldown":19.0,"icon":"red_forest_dragon_icon.png"},
		{"id":"time_weave","name":"时序编织","type":"passive","description":"缩短主动法术的施放间隔。","multiplier":0.1,"cooldown":0.0,"icon":"slot_bg_rare.png"},
	],
	"hunter": [
		{"id":"quick_shot","name":"疾风连射","type":"active","description":"快速射出多支箭矢。","multiplier":1.95,"cooldown":5.2,"icon":"Skill_LightningStrike.png"},
		{"id":"true_aim","name":"百步穿杨","type":"passive","description":"提高暴击与远程命中伤害。","multiplier":0.13,"cooldown":0.0,"icon":"Skill_Healing.png"},
		{"id":"explosive_arrow","name":"爆裂箭","type":"active","description":"命中后引发一圈爆炸伤害。","multiplier":2.45,"cooldown":8.5,"icon":"Skill_FireRing.png"},
		{"id":"evasion","name":"轻身术","type":"passive","description":"灵活闪避，降低受击频率。","multiplier":0.14,"cooldown":0.0,"icon":"slot_bg_uncommon.png"},
		{"id":"frost_trap","name":"霜纹陷阱","type":"active","description":"部署陷阱，触发寒霜伤害。","multiplier":2.15,"cooldown":10.0,"icon":"snow_hill_slime_icon.png"},
		{"id":"volley","name":"箭雨","type":"active","description":"从空中射下密集箭雨。","multiplier":2.8,"cooldown":13.0,"icon":"desert_manticora_icon.png"},
		{"id":"fieldcraft","name":"荒野生存","type":"passive","description":"提升生命、金币与掉落收获。","multiplier":0.1,"cooldown":0.0,"icon":"slot_bg_rare.png"},
		{"id":"phantom_arrow","name":"幻影箭","type":"active","description":"射出穿透护甲的幻影之箭。","multiplier":3.45,"cooldown":18.0,"icon":"red_forest_dragon_icon.png"},
	],
	"monk": [
		{"id":"healing_palm","name":"回春掌","type":"active","description":"掌劲伤敌，并恢复少量生命。","multiplier":1.8,"cooldown":6.5,"icon":"Skill_Healing.png"},
		{"id":"inner_breath","name":"吐纳","type":"passive","description":"提高生命回复与耐力。","multiplier":0.14,"cooldown":0.0,"icon":"slot_bg_uncommon.png"},
		{"id":"thunder_fist","name":"奔雷拳","type":"active","description":"快速拳击造成连续雷击伤害。","multiplier":2.35,"cooldown":7.4,"icon":"Skill_LightningStrike.png"},
		{"id":"flowing_guard","name":"流水护体","type":"passive","description":"以柔克刚，提升减伤能力。","multiplier":0.16,"cooldown":0.0,"icon":"icon_bg_helm.png"},
		{"id":"roundhouse","name":"回旋踢","type":"active","description":"腾身回旋踢击敌人。","multiplier":2.5,"cooldown":10.0,"icon":"Skill_FireRing.png"},
		{"id":"jade_breath","name":"玉息","type":"passive","description":"提高生命上限与恢复速度。","multiplier":0.12,"cooldown":0.0,"icon":"slot_bg_rare.png"},
		{"id":"skyfall_kick","name":"天坠踢","type":"active","description":"跃起后以重踢造成巨量伤害。","multiplier":3.1,"cooldown":15.0,"icon":"desert_manticora_icon.png"},
		{"id":"still_mind","name":"止水心","type":"passive","description":"集中精神，提升招式伤害。","multiplier":0.1,"cooldown":0.0,"icon":"red_forest_bear_icon.png"},
	],
}

const RARITIES := {
	"common":{"name":"普通","color":Color("#b8b7b2"),"weight":0.55,"multiplier":1.0,"frame":"slot_bg_common.png"},
	"uncommon":{"name":"精良","color":Color("#63cb80"),"weight":0.25,"multiplier":1.45,"frame":"slot_bg_uncommon.png"},
	"rare":{"name":"稀有","color":Color("#5e9eff"),"weight":0.125,"multiplier":2.05,"frame":"slot_bg_rare.png"},
	"epic":{"name":"史诗","color":Color("#c176ff"),"weight":0.06,"multiplier":3.0,"frame":"slot_bg_rare.png"},
	"legendary":{"name":"传说","color":Color("#f5c94b"),"weight":0.015,"multiplier":4.6,"frame":"slot_bg_legendary_1.png"},
}

const ZONES := [
	{"id":"greenwood","name":"低语林地","latin":"WHISPERING GREENWOOD","min_level":1,"enemy_hp":48,"enemy_attack":5,"xp":16,"gold_min":3,"gold_max":8,"background":"ForestSummaryBackground.png","monsters":["goblin","wolf","bear"],"icon":"goblin_warrior_icon.png"},
	{"id":"frostfall","name":"霜落荒原","latin":"FROSTFALL REACH","min_level":5,"enemy_hp":105,"enemy_attack":12,"xp":34,"gold_min":8,"gold_max":16,"background":"SnowHillSummaryBackground.png","monsters":["slime","frost_dragon","wolf"],"icon":"snow_hill_slime_icon.png"},
	{"id":"sunscar","name":"灼痕沙海","latin":"SUNSCAR EXPANSE","min_level":10,"enemy_hp":205,"enemy_attack":22,"xp":76,"gold_min":16,"gold_max":32,"background":"DesertSummaryBackground.png","monsters":["crocodile","manticore","dragon"],"icon":"red_desert_crocodile_icon.png"},
	{"id":"emberfall","name":"烬落堡垒","latin":"EMBERFALL KEEP","min_level":17,"enemy_hp":430,"enemy_attack":44,"xp":175,"gold_min":36,"gold_max":68,"background":"DungeonSummaryBackground.png","monsters":["demon_lord","dragon","bear"],"icon":"volcano_demon_lord_icon.png"},
]

const ROUTE_NODES := [
	{"id":"camp","name":"暮钟营地","zone":"greenwood","level":1,"x":0.08,"y":0.56,"kind":"camp","next":["wood_road"]},
	{"id":"wood_road","name":"苔木径","zone":"greenwood","level":1,"x":0.22,"y":0.47,"kind":"path","next":["moss_hollow","watch_ruins","mosswatch","old_lumberyard"]},
	{"id":"moss_hollow","name":"苔影洼地","zone":"greenwood","level":1,"x":0.37,"y":0.62,"kind":"battle","next":["watch_ruins"]},
	{"id":"watch_ruins","name":"守望者残垣","zone":"greenwood","level":3,"x":0.47,"y":0.36,"kind":"elite","next":["frost_gate"]},
	{"id":"mosswatch","name":"苔影瞭望台","zone":"greenwood","level":2,"x":0.34,"y":0.30,"kind":"battle","next":["watch_ruins"]},
	{"id":"old_lumberyard","name":"旧伐木场","zone":"greenwood","level":2,"x":0.31,"y":0.78,"kind":"battle","next":["moss_hollow"]},
	{"id":"frost_gate","name":"霜门隘口","zone":"frostfall","level":5,"x":0.60,"y":0.45,"kind":"gate","next":["frost_road"]},
	{"id":"frost_road","name":"雪脊驿道","zone":"frostfall","level":5,"x":0.69,"y":0.27,"kind":"battle","next":["ice_cavern","frost_watch"]},
	{"id":"frost_watch","name":"霜痕哨站","zone":"frostfall","level":6,"x":0.66,"y":0.73,"kind":"battle","next":["ice_cavern"]},
	{"id":"ice_cavern","name":"冰蚀洞窟","zone":"frostfall","level":7,"x":0.76,"y":0.57,"kind":"elite","next":["sunscar_oasis"]},
	{"id":"sunscar_oasis","name":"琥珀绿洲","zone":"sunscar","level":10,"x":0.79,"y":0.76,"kind":"gate","next":["sunscar_road"]},
	{"id":"sunscar_road","name":"烈风古道","zone":"sunscar","level":10,"x":0.88,"y":0.50,"kind":"battle","next":["emberbridge","sunscar_ruins"]},
	{"id":"sunscar_ruins","name":"沉沙遗迹","zone":"sunscar","level":12,"x":0.84,"y":0.84,"kind":"elite","next":["emberbridge"]},
	{"id":"emberbridge","name":"烬桥","zone":"emberfall","level":17,"x":0.92,"y":0.30,"kind":"gate","next":["ash_keep","ash_mines"]},
	{"id":"ash_mines","name":"灰烬矿坑","zone":"emberfall","level":18,"x":0.90,"y":0.82,"kind":"battle","next":["ash_keep"]},
	{"id":"ash_keep","name":"灰烬堡垒","zone":"emberfall","level":19,"x":0.94,"y":0.67,"kind":"boss","next":[]},
]

const ENEMIES := {
	"goblin":{"name":"林地劫掠者","icon":"goblin_warrior_icon.png","attack_scale":1.0},
	"wolf":{"name":"暮色之狼","icon":"wolf_icon.png","attack_scale":1.12},
	"bear":{"name":"绯林巨熊","icon":"red_forest_bear_icon.png","attack_scale":1.35},
	"slime":{"name":"霜痕黏兽","icon":"snow_hill_slime_icon.png","attack_scale":0.9},
	"frost_dragon":{"name":"霜翼巨龙","icon":"snow_hill_frost_dragon_icon.png","attack_scale":1.5},
	"crocodile":{"name":"红沙鳄","icon":"red_desert_crocodile_icon.png","attack_scale":1.2},
	"manticore":{"name":"沙海曼提柯","icon":"desert_manticora_icon.png","attack_scale":1.4},
	"dragon":{"name":"绯林飞龙","icon":"red_forest_dragon_icon.png","attack_scale":1.55},
	"demon_lord":{"name":"熔岩魔君","icon":"volcano_demon_lord_icon.png","attack_scale":1.8},
}

var class_id: String = "warrior"
var level: int = 1
var xp: int = 0
var xp_next: int = 65
var level_points: int = 0
var gold: int = 35
var route_node: String = "camp"
var current_zone: String = "greenwood"
var unlocked_zones: Array[String] = ["greenwood"]
var items: Array[Dictionary] = []
var equipment: Dictionary = {"weapon": {}, "armor": {}, "helm": {}, "ring": {}}
var skill_levels: Dictionary = {}
var settings: Dictionary = {}
var combat: Dictionary = {}
var log_entries: Array[String] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var next_item_id: int = 1
var last_saved_at: float = 0.0

const EQUIPMENT_SLOTS: Array[String] = ["weapon", "armor", "helm", "ring"]

func _init() -> void:
	reset_settings()

func reset_settings() -> void:
	settings = {
		"drop_rate_multiplier": 1.0,
		"attack_multiplier": 1.0,
		"xp_multiplier": 1.0,
		"gold_multiplier": 1.0,
		"starting_level": 1,
		"starting_skill_points": 0,
		"auto_equip": true,
		"offline_progress_cap_hours": 8.0,
	}

func new_game(selected_class: String = "warrior", seed: int = 1) -> void:
	class_id = selected_class if CLASS_DATA.has(selected_class) else "warrior"
	rng.seed = seed if seed != 0 else 1
	level = 1
	xp = 0
	xp_next = 65
	level_points = 0
	gold = 35
	route_node = "camp"
	current_zone = "greenwood"
	unlocked_zones = ["greenwood"]
	items.clear()
	equipment = {"weapon": {}, "armor": {}, "helm": {}, "ring": {}}
	skill_levels.clear()
	var first := String(SKILL_DATA[class_id][0].id)
	skill_levels[first] = 1
	combat = {"elapsed":0.0,"hp":0,"enemy_hp":0.0,"enemy_max_hp":0.0,"enemy_id":"","cooldown":0.0,"hero_cooldown":0.1,"skill_cooldown":1.0,"enemy_attack_timer":1.0,"phase":"travel","travel_progress":0.0,"travel_duration":2.4,"encounter_serial":0,"kill_count":0,"damage":0.0,"last_damage":0.0,"attack_serial":0,"skill_serial":0,"hit_flash":0.0}
	log_entries = ["旅程开始：暮钟营地外传来稀疏的脚步声。"]
	settings = settings.duplicate(true)
	apply_new_game_settings()
	combat.hp = max_hp()

func apply_new_game_settings() -> void:
	settings["drop_rate_multiplier"] = clampf(float(settings.get("drop_rate_multiplier", 1.0)), 0.0, 10.0)
	settings["attack_multiplier"] = clampf(float(settings.get("attack_multiplier", 1.0)), 0.25, 10.0)
	settings["xp_multiplier"] = clampf(float(settings.get("xp_multiplier", 1.0)), 0.1, 10.0)
	settings["gold_multiplier"] = clampf(float(settings.get("gold_multiplier", 1.0)), 0.0, 10.0)
	settings["offline_progress_cap_hours"] = clampf(float(settings.get("offline_progress_cap_hours", 8.0)), 0.0, 24.0)
	level = clampi(int(settings.get("starting_level", 1)), 1, 100)
	level_points = clampi(int(settings.get("starting_skill_points", 0)), 0, 999)
	xp_next = xp_to_next(level)
	unlocked_zones = ["greenwood"]
	for zone: Dictionary in ZONES:
		if level >= int(zone.min_level) and not unlocked_zones.has(zone.id): unlocked_zones.append(zone.id)

func set_setting(key: String, value: Variant) -> void:
	if not settings.has(key): return
	match key:
		"drop_rate_multiplier", "gold_multiplier": settings[key] = clampf(float(value), 0.0, 10.0)
		"attack_multiplier": settings[key] = clampf(float(value), 0.25, 10.0)
		"xp_multiplier": settings[key] = clampf(float(value), 0.1, 10.0)
		"offline_progress_cap_hours": settings[key] = clampf(float(value), 0.0, 24.0)
		"starting_level": settings[key] = clampi(int(value), 1, 100)
		"starting_skill_points": settings[key] = clampi(int(value), 0, 999)
		"auto_equip": settings[key] = bool(value)
	if key == "attack_multiplier" and not combat.is_empty():
		combat["damage"] = hero_stats().attack

func set_level_local(value: int) -> void:
	level = clampi(value, 1, 100)
	xp = 0
	xp_next = xp_to_next(level)
	_refresh_zone_unlocks()
	combat["hp"] = max_hp()
	add_log("本地设置 · 当前等级调整为 %d" % level)

func set_skill_points_local(value: int) -> void:
	level_points = clampi(value, 0, 999)
	add_log("本地设置 · 当前技能点调整为 %d" % level_points)

func _refresh_zone_unlocks() -> void:
	unlocked_zones.clear()
	for zone: Dictionary in ZONES:
		if level >= int(zone.min_level) and not unlocked_zones.has(zone.id):
			unlocked_zones.append(zone.id)
	if unlocked_zones.is_empty():
		unlocked_zones.append("greenwood")
	if int(_route_node(route_node).get("level", 1)) > level:
		route_node = "camp"
		current_zone = "greenwood"

func get_drop_chance() -> float:
	return clampf(0.24 * float(settings.get("drop_rate_multiplier", 1.0)), 0.0, 1.0)

func set_class(selected_class: String) -> void:
	if not CLASS_DATA.has(selected_class): return
	var old_level := level
	var old_points := level_points
	new_game(selected_class, rng.randi())
	level = old_level
	level_points = old_points
	unlocked_zones = ["greenwood"]
	for zone: Dictionary in ZONES:
		if level >= int(zone.min_level) and not unlocked_zones.has(zone.id): unlocked_zones.append(zone.id)
	combat.hp = max_hp()

func hero_stats() -> Dictionary:
	var hero: Dictionary = CLASS_DATA.get(class_id, CLASS_DATA.warrior)
	var attack := float(hero.attack) + float(level - 1) * 2.1
	var defense := float(hero.defense) + float(level - 1) * 0.7
	var health := float(hero.hp) + float(level - 1) * 9.0
	for slot: String in equipment:
		var item: Dictionary = equipment[slot]
		if item.is_empty(): continue
		attack += float(item.get("attack", 0))
		defense += float(item.get("defense", 0))
		health += float(item.get("hp", 0))
	var passive_bonus := 0.0
	for skill: Dictionary in SKILL_DATA[class_id]:
		if skill.type == "passive": passive_bonus += float(skill_levels.get(skill.id, 0)) * float(skill.multiplier)
	attack = (attack + passive_bonus * attack) * float(settings.get("attack_multiplier", 1.0))
	return {"max_hp":roundi(health),"attack":roundi(attack),"defense":roundi(defense),"speed":float(hero.speed)}

func max_hp() -> int:
	return int(hero_stats().max_hp)

func xp_to_next(target_level: int) -> int:
	return maxi(65, roundi(65.0 * pow(float(maxi(1, target_level)), 1.42)))

func get_skills() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var index := 0
	for skill: Dictionary in SKILL_DATA[class_id]:
		var copy := skill.duplicate(true)
		copy["unlock_level"] = int(skill.get("unlock_level", [1, 3, 5, 8, 12, 16, 22, 28][mini(index, 7)]))
		copy["rank"] = int(skill_levels.get(skill.id, 0))
		copy["unlocked"] = copy.rank > 0 or copy.unlock_level <= level
		result.append(copy)
		index += 1
	return result

func _active_skill() -> Dictionary:
	var selected_id := String(combat.get("equipped_skill_id", ""))
	if not selected_id.is_empty():
		for selected: Dictionary in SKILL_DATA[class_id]:
			if selected.id == selected_id and selected.type == "active":
				var selected_rank := int(skill_levels.get(selected.id, 0))
				if selected_rank > 0 or level >= int(selected.get("unlock_level", 1)):
					var selected_copy := selected.duplicate(true)
					selected_copy["rank"] = maxi(1, selected_rank)
					return selected_copy
	for skill: Dictionary in SKILL_DATA[class_id]:
		if skill.type != "active": continue
		var rank := int(skill_levels.get(skill.id, 0))
		var index: int = SKILL_DATA[class_id].find(skill)
		var required_level := int(skill.get("unlock_level", [1, 3, 5, 8, 12, 16, 22, 28][mini(index, 7)]))
		if rank > 0 or level >= required_level:
			var active := skill.duplicate(true)
			active["rank"] = maxi(1, rank)
			return active
	return SKILL_DATA[class_id][0]

func get_active_skills() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for skill: Dictionary in get_skills():
		if skill.type == "active" and bool(skill.unlocked): out.append(skill)
	return out

func equip_skill(skill_id: String) -> bool:
	for skill: Dictionary in SKILL_DATA[class_id]:
		if skill.id != skill_id or skill.type != "active": continue
		var rank := int(skill_levels.get(skill_id, 0))
		if rank <= 0 and level < int(skill.get("unlock_level", 1)): return false
		combat["equipped_skill_id"] = skill_id
		combat["skill_cooldown"] = 0.0
		add_log("已装备技艺 · %s" % skill.name)
		return true
	return false

func unlock_skill(skill_id: String) -> bool:
	for skill: Dictionary in SKILL_DATA[class_id]:
		if skill.id != skill_id: continue
		if level < int(skill.get("unlock_level", 1)) or level_points < 1: return false
		skill_levels[skill_id] = int(skill_levels.get(skill_id, 0)) + 1
		level_points -= 1
		add_log("技艺提升：%s · 等级 %d" % [skill.name, skill_levels[skill_id]])
		return true
	return false

func get_current_zone() -> Dictionary:
	for zone: Dictionary in ZONES:
		if zone.id == current_zone: return zone
	return ZONES[0]

func get_route_nodes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for node: Dictionary in ROUTE_NODES:
		var copy := node.duplicate(true)
		copy["unlocked"] = level >= int(node.level) and (node.id == "camp" or _node_has_unlocked_parent(node.id))
		copy["cleared"] = bool(combat.get("cleared_nodes", []).has(node.id))
		copy["selected"] = route_node == node.id
		out.append(copy)
	return out

func _node_has_unlocked_parent(target: String) -> bool:
	if target == "camp": return true
	for node: Dictionary in ROUTE_NODES:
		if Array(node.next).has(target) and (level >= int(node.level) or node.id == route_node):
			if level >= int(node.level): return true
	return false

func build_route_path(target: String) -> Array[String]:
	var parents: Dictionary = {"camp":""}
	var queue: Array[String] = ["camp"]
	while not queue.is_empty():
		var current: String = queue.pop_front()
		if current == target: break
		var row := _route_node(current)
		for neighbor: String in row.get("next", []):
			if parents.has(neighbor): continue
			var next_row := _route_node(neighbor)
			if level < int(next_row.get("level", 999)): continue
			parents[neighbor] = current
			queue.push_back(neighbor)
	if not parents.has(target): return []
	var path: Array[String] = []
	var cursor := target
	while cursor != "":
		path.push_front(cursor)
		cursor = parents[cursor]
	return path

func _route_node(id: String) -> Dictionary:
	for node: Dictionary in ROUTE_NODES:
		if node.id == id: return node
	return {}

func select_route(id: String) -> bool:
	var path := build_route_path(id)
	if path.is_empty(): return false
	route_node = id
	var node := _route_node(id)
	current_zone = String(node.get("zone", current_zone))
	combat.enemy_hp = 0.0
	combat.cooldown = 0.15
	add_log("踏上新路：%s" % node.get("name", "远征路径"))
	return true

func _ensure_enemy() -> void:
	if String(combat.get("phase", "battle")) != "battle" or combat.enemy_hp > 0.0 or float(combat.cooldown) > 0.0: return
	var area := get_current_zone()
	var options: Array = area.monsters
	var kind: String = String(options[rng.randi_range(0, options.size() - 1)])
	var enemy: Dictionary = ENEMIES[kind]
	var hp_scale := 1.0 + maxf(0.0, float(level - int(area.min_level))) * 0.018
	combat.enemy_id = kind
	combat.enemy_name = enemy.name
	combat.enemy_icon = enemy.icon
	combat.enemy_max_hp = roundf(float(area.enemy_hp) * rng.randf_range(0.82, 1.18) * hp_scale)
	combat.enemy_hp = combat.enemy_max_hp
	combat.enemy_attack_timer = 0.8
	combat.encounter_serial += 1

func _begin_travel() -> void:
	combat["phase"] = "travel"
	combat["travel_progress"] = 0.0
	combat["travel_duration"] = 2.4
	combat["enemy_hp"] = 0.0
	combat["enemy_max_hp"] = 0.0
	combat["cooldown"] = 0.0

func _finish_travel() -> void:
	combat["phase"] = "battle"
	combat["travel_progress"] = 1.0
	combat["cooldown"] = 0.15

func advance_seconds(seconds: float) -> void:
	var remain := clampf(seconds, 0.0, 8.0 * 3600.0)
	while remain > 0.0001:
		var delta := minf(remain, 0.25)
		_step(delta)
		remain -= delta

func _step(delta: float) -> void:
	var zone: Dictionary = get_current_zone()
	combat.elapsed += delta
	combat.cooldown = maxf(0.0, float(combat.cooldown) - delta)
	combat.hero_cooldown = maxf(0.0, float(combat.hero_cooldown) - delta)
	combat.skill_cooldown = maxf(0.0, float(combat.skill_cooldown) - delta)
	combat.hit_flash = maxf(0.0, float(combat.hit_flash) - delta)
	if String(combat.get("phase", "battle")) == "travel":
		var duration := maxf(0.1, float(combat.get("travel_duration", 2.4)))
		combat["travel_progress"] = minf(1.0, float(combat.get("travel_progress", 0.0)) + delta / duration)
		if float(combat.travel_progress) >= 1.0:
			_finish_travel()
		else:
			return
	if combat.hp <= 0.0:
		combat.hp = max_hp()
		combat.enemy_hp = 0.0
		combat.cooldown = 1.8
		add_log("英雄在暮钟营地整备后重新出发。")
		return
	_ensure_enemy()
	if combat.enemy_hp <= 0.0: return
	var damage := 0.0
	var skill_hit := false
	if combat.skill_cooldown <= 0.0:
		var skill: Dictionary = _active_skill()
		var rank := int(skill_levels.get(skill.id, 1))
		damage = float(hero_stats().attack) * (float(skill.multiplier) + float(rank - 1) * 0.28)
		combat.skill_cooldown = maxf(1.0, float(skill.cooldown) - float(rank - 1) * 0.06)
		combat.skill_serial += 1
		skill_hit = true
		if skill.id == "healing_palm": combat.hp = minf(float(max_hp()), float(combat.hp) + damage * 0.22)
	elif combat.hero_cooldown <= 0.0:
		damage = float(hero_stats().attack) * rng.randf_range(0.82, 1.18)
		combat.hero_cooldown = 1.0 / float(hero_stats().speed)
	if damage > 0.0:
		combat.enemy_hp -= damage
		combat.damage = roundi(damage)
		if not skill_hit: combat.attack_serial += 1
		combat.hit_flash = 0.18
	if combat.enemy_hp <= 0.0:
		combat.enemy_hp = 0.0
		combat.kill_count += 1
		var gold_award := roundi(rng.randf_range(float(zone.gold_min), float(zone.gold_max)) * float(settings.gold_multiplier))
		gold += gold_award
		_gain_xp(roundi(float(zone.xp) * float(settings.xp_multiplier)))
		combat.cooldown = 0.6
		add_log("击败 %s · +%d 金币 · +%d 经验" % [combat.enemy_name, gold_award, zone.xp])
		_drop_item()
		_begin_travel()
		return
	combat.enemy_attack_timer = float(combat.get("enemy_attack_timer", 1.0)) - delta
	if combat.enemy_attack_timer <= 0.0:
		var enemy: Dictionary = ENEMIES[String(combat.enemy_id)]
		var incoming := float(zone.enemy_attack) * float(enemy.attack_scale) * rng.randf_range(0.82, 1.18)
		incoming = maxf(1.0, incoming - float(hero_stats().defense) * 0.35)
		combat.hp = maxf(0.0, float(combat.hp) - incoming)
		combat.enemy_attack_timer = rng.randf_range(1.35, 1.9)
		combat.hit_flash = 0.22

func _gain_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_next:
		xp -= xp_next
		level += 1
		level_points += 1
		xp_next = xp_to_next(level)
		combat.hp = max_hp()
		for zone: Dictionary in ZONES:
			if level >= int(zone.min_level) and not unlocked_zones.has(zone.id): unlocked_zones.append(zone.id)
		add_log("升至 %d 级 · 获得 1 点技能点" % level)

func _drop_item() -> void:
	var multiplier := float(settings.drop_rate_multiplier)
	var chance := get_drop_chance()
	if rng.randf() > chance: return
	var rarity := roll_rarity()
	var slots := ["weapon", "armor", "helm", "ring"]
	var slot: String = slots[rng.randi_range(0, slots.size() - 1)]
	var area := get_current_zone()
	var item := make_test_item(rarity)
	item.id = "local_item_%d" % next_item_id
	next_item_id += 1
	item.slot = slot
	item.name = {"weapon":"旅人长刃","armor":"守望护甲","helm":"巡林头盔","ring":"古银戒指"}[slot]
	var base := 2.0 + float(level) * 1.45
	var rarity_data: Dictionary = RARITIES[rarity]
	item.attack = roundi(base * rarity_data.multiplier * (1.0 if slot == "weapon" else 0.28))
	item.defense = roundi(base * rarity_data.multiplier * (0.48 if slot != "weapon" else 0.0))
	item.hp = roundi(base * rarity_data.multiplier * (1.2 if slot == "armor" else 0.3))
	item.sell_value = roundi(base * 2.0 * rarity_data.multiplier)
	item.icon = {"weapon":"BrokenSword.png","armor":"icon_bg_chest.png","helm":"icon_bg_helm.png","ring":"icon_bg_ring.png"}[slot]
	item.area = area.id
	items.push_front(item)
	if items.size() > 100: items.resize(100)
	if bool(settings.auto_equip) and _item_score(item) > _item_score(equipment.get(slot, {})):
		var previous: Dictionary = equipment.get(slot, {})
		if not previous.is_empty(): items.push_back(previous)
		equipment[slot] = item
		items = items.filter(func(candidate: Dictionary) -> bool: return candidate.id != item.id)
		add_log("自动穿戴 %s · %s" % [rarity_data.name, item.name])
	else:
		add_log("发现%s装备 · %s" % [rarity_data.name, item.name])

func _item_score(item: Dictionary) -> float:
	if item.is_empty(): return -1.0
	return float(item.attack) + float(item.defense) * 1.35 + float(item.hp) * 0.16

func get_inventory_items_ordered() -> Array[Dictionary]:
	var slot_order := {"weapon": 0, "armor": 1, "helm": 2, "ring": 3}
	var ordered: Array[Dictionary] = []
	for item: Dictionary in items:
		ordered.append(item)
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var a_slot := int(slot_order.get(String(a.get("slot", "")), 99))
			var b_slot := int(slot_order.get(String(b.get("slot", "")), 99))
			if a_slot != b_slot: return a_slot < b_slot
			var a_rarity := String(a.get("rarity", "common"))
			var b_rarity := String(b.get("rarity", "common"))
			var a_weight := float(RARITIES.get(a_rarity, RARITIES["common"]).weight)
			var b_weight := float(RARITIES.get(b_rarity, RARITIES["common"]).weight)
			if a_weight != b_weight: return a_weight > b_weight
			return String(a.get("id", "")) < String(b.get("id", ""))
	)
	return ordered

func get_equipment_slots() -> Array[String]:
	return EQUIPMENT_SLOTS.duplicate()

func roll_rarity() -> String:
	var total := 0.0
	for key: String in RARITIES: total += float(RARITIES[key].weight)
	var roll := rng.randf() * total
	var acc := 0.0
	for key: String in RARITIES:
		acc += float(RARITIES[key].weight)
		if roll <= acc: return key
	return "common"

func make_test_item(rarity: String) -> Dictionary:
	var key := rarity if RARITIES.has(rarity) else "common"
	var row: Dictionary = RARITIES[key]
	return {"id":"test_%s" % key,"name":"试炼装备","slot":"weapon","rarity":key,"rarity_name":row.name,"rarity_color":row.color,"attack":roundi(8.0 * row.multiplier),"defense":0,"hp":0,"sell_value":roundi(12.0 * row.multiplier),"icon":"BrokenSword.png","frame":row.frame}

func equip_item(item_id: String) -> bool:
	for index in items.size():
		if items[index].id != item_id: continue
		var item: Dictionary = items[index]
		var old: Dictionary = equipment.get(item.slot, {})
		items.remove_at(index)
		if not old.is_empty(): items.push_back(old)
		equipment[item.slot] = item
		return true
	return false

func sell_item(item_id: String) -> int:
	for index in items.size():
		if items[index].id != item_id: continue
		var item: Dictionary = items[index]
		items.remove_at(index)
		var amount := int(item.sell_value)
		gold += amount
		return amount
	return 0

func upgrade_skill(skill_id: String) -> bool:
	if level_points < 1: return false
	for index in range(SKILL_DATA[class_id].size()):
		var skill: Dictionary = SKILL_DATA[class_id][index]
		if skill.id != skill_id: continue
		var required_level := int(skill.get("unlock_level", [1, 3, 5, 8, 12, 16, 22, 28][mini(index, 7)]))
		if level < required_level: return false
		skill_levels[skill_id] = int(skill_levels.get(skill_id, 0)) + 1
		level_points -= 1
		add_log("习得或强化技艺 · %s %d 级" % [skill.name, skill_levels[skill_id]])
		return true
	return false

func add_xp_cheat(amount: int) -> void:
	_gain_xp(maxi(0, amount))

func add_log(message: String) -> void:
	log_entries.push_front(message)
	if log_entries.size() > 40: log_entries.resize(40)

func save_local(path: String = "user://profile.json") -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null: return false
	last_saved_at = Time.get_unix_time_from_system()
	var data := {"version":1,"class_id":class_id,"level":level,"xp":xp,"xp_next":xp_next,"level_points":level_points,"gold":gold,"route_node":route_node,"current_zone":current_zone,"unlocked_zones":unlocked_zones,"items":items,"equipment":equipment,"skill_levels":skill_levels,"settings":settings,"combat":combat,"log_entries":log_entries,"next_item_id":next_item_id,"saved_at":last_saved_at}
	file.store_string(JSON.stringify(data))
	file.close()
	return true

func load_local(path: String = "user://profile.json") -> bool:
	if not FileAccess.file_exists(path): return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary or int(parsed.get("version", 0)) != 1: return false
	class_id = String(parsed.get("class_id", "warrior"))
	if not CLASS_DATA.has(class_id): class_id = "warrior"
	level = clampi(int(parsed.get("level", 1)), 1, 100)
	xp = maxi(0, int(parsed.get("xp", 0)))
	xp_next = xp_to_next(level)
	level_points = clampi(int(parsed.get("level_points", 0)), 0, 999)
	gold = maxi(0, int(parsed.get("gold", 0)))
	route_node = String(parsed.get("route_node", "camp"))
	current_zone = String(parsed.get("current_zone", "greenwood"))
	unlocked_zones.assign(parsed.get("unlocked_zones", ["greenwood"]))
	items.assign(parsed.get("items", []))
	equipment = parsed.get("equipment", {"weapon":{},"armor":{},"helm":{},"ring":{}})
	skill_levels = parsed.get("skill_levels", {})
	settings = parsed.get("settings", settings).duplicate(true)
	combat = parsed.get("combat", combat).duplicate(true)
	log_entries.assign(parsed.get("log_entries", []))
	next_item_id = maxi(1, int(parsed.get("next_item_id", 1)))
	last_saved_at = float(parsed.get("saved_at", Time.get_unix_time_from_system()))
	apply_settings(false)
	if float(combat.hp) <= 0.0: combat.hp = max_hp()
	return true

func apply_settings(apply_starting_values: bool = true) -> void:
	settings["drop_rate_multiplier"] = clampf(float(settings.get("drop_rate_multiplier",1.0)),0.0,10.0)
	settings["attack_multiplier"] = clampf(float(settings.get("attack_multiplier",1.0)),0.25,10.0)
	settings["xp_multiplier"] = clampf(float(settings.get("xp_multiplier",1.0)),0.1,10.0)
	settings["gold_multiplier"] = clampf(float(settings.get("gold_multiplier",1.0)),0.0,10.0)
	settings["starting_level"] = clampi(int(settings.get("starting_level",1)),1,100)
	settings["starting_skill_points"] = clampi(int(settings.get("starting_skill_points",0)),0,999)
	if apply_starting_values:
		level = int(settings.starting_level)
		level_points = int(settings.starting_skill_points)
		xp = 0
		xp_next = xp_to_next(level)
		unlocked_zones = ["greenwood"]
		for area: Dictionary in ZONES:
			if level >= int(area.min_level) and not unlocked_zones.has(area.id): unlocked_zones.append(area.id)
		combat.hp = max_hp()

func apply_shop_credit(amount: int) -> void:
	gold = maxi(0, gold + amount)
	add_log("设置工具 · 金币 %s%d" % ["+" if amount >= 0 else "", amount])
