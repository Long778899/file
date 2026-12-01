extends Node2D

const GameState = preload("res://scripts/game_state.gd")
const ART := "res://assets/art/"
const VFX := "res://assets/vfx/"
var game: GameState = GameState.new()
var font: Font
var class_dialog: Window
var settings_dialog: Window
var main_pages: Dictionary = {}
var route_board: Control
var log_box: VBoxContainer
var inventory_grid: GridContainer
var skill_grid: GridContainer
var stage: Control
var stage_effects: Control
var flash_layer: ColorRect
var hero_sprite: TextureRect
var enemy_sprite: TextureRect
var enemy_bar: ProgressBar
var hp_bar: ProgressBar
var main_layer: CanvasLayer
var current_page := "journey"
var last_attack_serial := 0
var last_skill_serial := 0
var skill_cooldown_label: Label
var travel_progress_bar: ProgressBar
var travel_status_label: Label
var active_settings_notice: Label
var slide_values: Dictionary = {}
var saved_at_seconds := 0.0
var offline_seconds := 0.0
var syncing_settings_controls := false
var profile_path := "user://profile.json"

func _ready() -> void:
	if ResourceLoader.exists("res://assets/fonts/NotoSansCJK-Regular.ttc"):
		font = load("res://assets/fonts/NotoSansCJK-Regular.ttc") as Font
	if not game.load_local(profile_path):
		game.new_game("warrior", int(Time.get_unix_time_from_system()))
		game.apply_settings(true)
	else:
		var saved_real: float = game.last_saved_at
		offline_seconds = maxf(0.0, Time.get_unix_time_from_system() - saved_real)
		game.advance_seconds(minf(offline_seconds, float(game.settings.offline_progress_cap_hours) * 3600.0))
		if offline_seconds > 60.0: game.add_log("离线进度已结算 · %s" % _format_duration(minf(offline_seconds, float(game.settings.offline_progress_cap_hours) * 3600.0)))
	_build_root()
	_refresh_all()
	get_viewport().size_changed.connect(_on_window_resized)
	set_process(true)
	set_process_unhandled_key_input(true)

func _process(delta: float) -> void:
	game.advance_seconds(delta)
	_update_encounter_motion()
	if int(game.combat.attack_serial) != last_attack_serial:
		last_attack_serial = int(game.combat.attack_serial)
		_spawn_combat_feedback(false)
	if int(game.combat.skill_serial) != last_skill_serial:
		last_skill_serial = int(game.combat.skill_serial)
		_spawn_combat_feedback(true)
	_update_hud_live()
	if float(game.combat.elapsed) - saved_at_seconds > 15.0:
		saved_at_seconds = float(game.combat.elapsed)
		game.save_local(profile_path)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				if class_dialog: class_dialog.hide()
				if settings_dialog: settings_dialog.hide()
			KEY_I: _show_page("inventory")
			KEY_S: _show_page("skills")
			KEY_M: _show_page("journey")

func _build_root() -> void:
	main_layer = CanvasLayer.new()
	add_child(main_layer)
	var bg := ColorRect.new()
	bg.color = Color("#191815")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main_layer.add_child(bg)
	var shell := VBoxContainer.new()
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.add_theme_constant_override("separation", 0)
	main_layer.add_child(shell)
	shell.add_child(_build_header())
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 0)
	shell.add_child(columns)
	columns.add_child(_build_hero_sidebar())
	columns.add_child(_build_center_area())
	columns.add_child(_build_journal_sidebar())
	_build_class_dialog()
	_build_settings_dialog()

func _build_header() -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size.y = 68
	p.add_theme_stylebox_override("panel", _style("#201f1b", "#49443a", 1))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	p.add_child(_pad(row, 20, 9, 20, 8))
	row.add_child(_label("✦", 22, Color("#d1a76a"), true))
	var brand := VBoxContainer.new()
	brand.add_child(_label("DESKRAWL", 17, Color("#e1d4bc"), true))
	brand.add_child(_label("离线远征 · WINDOWS 单机版", 9, Color("#857b6b")))
	row.add_child(brand)
	row.add_child(_spacer())
	row.add_child(_label("●  LOCAL PROFILE   /   OFFLINE", 10, Color("#9db49b")))
	row.add_child(_spacer())
	var saved := _label("本地存档 · 已保存", 9, Color("#978b77")); saved.name = "SaveStatus"; row.add_child(saved)
	row.add_child(_button("⚙ 设置", _open_settings))
	row.add_child(_button("↻ 新旅程", _open_new_game))
	return p

func _build_hero_sidebar() -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size.x = 256
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", _style("#20201c", "#484239", 1))
	var col := VBoxContainer.new(); col.add_theme_constant_override("separation", 8)
	p.add_child(_pad(col, 15, 14, 15, 12))
	col.add_child(_section_title("远征者档案", "PROFILE · 01"))
	var portrait := TextureRect.new(); portrait.name = "HeroPortrait"; portrait.custom_minimum_size = Vector2(220,188); portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	col.add_child(portrait)
	var name_row := HBoxContainer.new(); var title := _label("灰烬行者", 17, Color("#e3d4bb"), true); title.name = "HeroName"; name_row.add_child(title); name_row.add_child(_spacer()); var hero_class_label := _label("WARRIOR", 9, Color("#a78a62")); hero_class_label.name = "HeroClass"; name_row.add_child(hero_class_label); col.add_child(name_row)
	var level_row := HBoxContainer.new(); level_row.add_child(_label("英雄等级", 10, Color("#a09786"))); level_row.add_child(_spacer()); var lv := _label("LV. 1", 10, Color("#d8b66e")); lv.name = "LevelText"; level_row.add_child(lv); col.add_child(level_row)
	var xp := ProgressBar.new(); xp.name = "XPBar"; xp.show_percentage = false; xp.custom_minimum_size.y = 8; xp.max_value = 65; xp.add_theme_stylebox_override("background",_style("#39352d","#39352d",4)); xp.add_theme_stylebox_override("fill",_style("#c7a35f","#c7a35f",4)); col.add_child(xp)
	var xp_text := _label("0 / 65 XP",9,Color("#8f8574")); xp_text.name = "XPText"; col.add_child(xp_text)
	col.add_child(_section_title("战斗属性", "HERO ATTRIBUTES"))
	for pair in [["攻击","AttackValue"],["护甲","DefenseValue"],["攻速","SpeedValue"]]:
		var row := HBoxContainer.new(); row.add_child(_label(pair[0],10,Color("#958b7b"))); row.add_child(_spacer()); var value := _label("0",10,Color("#d6c4a4")); value.name = pair[1]; row.add_child(value); col.add_child(row)
	var hp_title := HBoxContainer.new(); hp_title.add_child(_label("生命",10,Color("#a09786"))); hp_title.add_child(_spacer()); var hp_text := _label("159 / 159",10,Color("#c3b59d")); hp_text.name = "HPText"; hp_title.add_child(hp_text); col.add_child(hp_title)
	hp_bar = ProgressBar.new(); hp_bar.name = "HPBar"; hp_bar.show_percentage = false; hp_bar.custom_minimum_size.y = 8; hp_bar.max_value = 100; hp_bar.add_theme_stylebox_override("background",_style("#472c29","#472c29",4)); hp_bar.add_theme_stylebox_override("fill",_style("#b86457","#b86457",4)); col.add_child(hp_bar)
	var gold := HBoxContainer.new(); gold.add_child(_texture("GoldCoin.png",20,20)); gold.add_child(_label("持有金币",10,Color("#a2967e"))); gold.add_child(_spacer()); var g := _label("35",12,Color("#e1bf70")); g.name="GoldValue"; gold.add_child(g); col.add_child(gold)
	col.add_child(_section_title("职业", "CHOOSE YOUR CLASS"))
	var classes := HBoxContainer.new(); classes.add_theme_constant_override("separation",4)
	for id in GameState.CLASS_DATA.keys():
		var b := _button(String(GameState.CLASS_DATA[id].name), _open_new_game); b.name="Class_"+String(id); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; b.custom_minimum_size.y=32; classes.add_child(b)
	col.add_child(classes)
	col.add_child(_spacer())
	col.add_child(_label("本地存档 · 无账号 · 无网络服务",9,Color("#6e695e")))
	return p

func _build_center_area() -> Control:
	var center := VBoxContainer.new(); center.size_flags_horizontal=Control.SIZE_EXPAND_FILL; center.size_flags_vertical=Control.SIZE_EXPAND_FILL
	center.add_child(_build_nav())
	var scroll := ScrollContainer.new(); scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL; scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; center.add_child(scroll)
	var page_root := VBoxContainer.new(); page_root.name="PageRoot"; page_root.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(_pad(page_root,20,16,20,16))
	var content := VBoxContainer.new(); content.name="Page_journey"; content.size_flags_horizontal=Control.SIZE_EXPAND_FILL; content.add_theme_constant_override("separation",8); page_root.add_child(content)
	main_pages["journey"] = content
	content.add_child(_build_heading())
	content.add_child(_build_stage())
	content.add_child(_build_battle_controls())
	content.add_child(_build_route_board())
	content.add_child(_build_field_log())
	main_pages["inventory"] = _build_inventory_page(); page_root.add_child(main_pages["inventory"])
	main_pages["skills"] = _build_skills_page(); page_root.add_child(main_pages["skills"])
	return center

func _build_nav() -> Control:
	var p:=PanelContainer.new(); p.custom_minimum_size.y=48; p.add_theme_stylebox_override("panel",_style("#211f1c","#484239",0))
	var row:=HBoxContainer.new(); row.add_theme_constant_override("separation",4); p.add_child(_pad(row,20,6,20,6))
	for pair in [["journey","01  远征"],["inventory","02  装备与行囊"],["skills","03  技能列表"]]:
		var b:=_button(pair[1],_show_page.bind(String(pair[0]))); b.name="Nav_"+String(pair[0]); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; row.add_child(b)
	return p

func _build_heading() -> Control:
	var col:=VBoxContainer.new(); col.add_theme_constant_override("separation",4)
	var top:=HBoxContainer.new(); top.add_child(_label("THE CHRONICLE OF ASH",9,Color("#a0825b"))); top.add_child(_spacer()); var chapter:=_label("CHAPTER I · GREENWOOD",9,Color("#9b8d73")); chapter.name="Chapter"; top.add_child(chapter); col.add_child(top)
	var title_row:=HBoxContainer.new(); var title:=_label("低语林地",27,Color("#e4d6bf"),true); title.name="ZoneTitle"; title_row.add_child(title); title_row.add_child(_spacer()); var danger:=_label("危险等级 · Ⅰ",10,Color("#c98c5a")); danger.name="ZoneDanger"; title_row.add_child(danger); col.add_child(title_row)
	var desc:=_label("薄雾低垂，古木间有脚步声应和。",11,Color("#938978")); desc.name="ZoneDescription"; col.add_child(desc)
	return col

func _build_stage() -> Control:
	var panel:=PanelContainer.new(); panel.name="BattlePanel"; panel.custom_minimum_size.y=365; panel.add_theme_stylebox_override("panel",_style("#171613","#625540",0,0,1))
	var box:=Control.new(); box.custom_minimum_size.y=363; panel.add_child(box)
	var bg:=TextureRect.new(); bg.name="StageBackground"; bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR; bg.modulate=Color(0.78,0.78,0.78,1); box.add_child(bg)
	var veil:=ColorRect.new(); veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); veil.mouse_filter=Control.MOUSE_FILTER_IGNORE; veil.color=Color(0.03,0.03,0.025,0.28); box.add_child(veil)
	var top:=HBoxContainer.new(); top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); top.offset_left=16; top.offset_right=-16; top.offset_top=11; top.offset_bottom=34; var loc:=_label("WHISPERING GREENWOOD",9,Color("#ded0b7")); loc.name="StageLocation"; top.add_child(loc); top.add_child(_spacer()); top.add_child(_label("●  旅途仍在继续",10,Color("#a9bb91"))); box.add_child(top)
	var center:=CenterContainer.new(); center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); center.offset_top=28; center.offset_bottom=-22; box.add_child(center)
	var duel:=HBoxContainer.new(); duel.custom_minimum_size=Vector2(600,250); duel.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; duel.add_theme_constant_override("separation",36); center.add_child(duel)
	var hero_col:=_build_stage_character(true); hero_col.size_flags_horizontal=Control.SIZE_EXPAND_FILL; duel.add_child(hero_col)
	duel.add_child(_label("⚔",26,Color("#cba16a"),true))
	var enemy_col:=_build_stage_character(false); enemy_col.size_flags_horizontal=Control.SIZE_EXPAND_FILL; duel.add_child(enemy_col)
	var footer:=HBoxContainer.new(); footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); footer.offset_left=16; footer.offset_right=-16; footer.offset_top=-32; footer.offset_bottom=-8; footer.add_child(_label("自动战斗",9,Color("#d4c5a8"))); footer.add_child(_spacer()); var kills:=_label("战绩 0",9,Color("#d4c5a8")); kills.name="KillCount"; footer.add_child(kills); box.add_child(footer)
	var travel:=VBoxContainer.new(); travel.name="TravelStatus"; travel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); travel.offset_left=180; travel.offset_right=-180; travel.offset_top=-66; travel.offset_bottom=-38; travel.mouse_filter=Control.MOUSE_FILTER_IGNORE; travel.add_theme_constant_override("separation",2); travel_status_label=_label("正在前往遭遇地点…",9,Color("#d0bd99")); travel_status_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; travel.add_child(travel_status_label); travel_progress_bar=ProgressBar.new(); travel_progress_bar.show_percentage=false; travel_progress_bar.custom_minimum_size.y=5; travel_progress_bar.add_theme_stylebox_override("background",_style("#3d382e","#3d382e",3)); travel_progress_bar.add_theme_stylebox_override("fill",_style("#b98955","#b98955",3)); travel.add_child(travel_progress_bar); box.add_child(travel)
	stage_effects=Control.new(); stage_effects.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); stage_effects.mouse_filter=Control.MOUSE_FILTER_IGNORE; box.add_child(stage_effects)
	flash_layer=ColorRect.new(); flash_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); flash_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE; flash_layer.color=Color(0.72,0.2,0.13,0.0); box.add_child(flash_layer)
	return panel

func _build_stage_character(hero: bool) -> Control:
	var col:=VBoxContainer.new(); col.alignment=BoxContainer.ALIGNMENT_CENTER; col.add_theme_constant_override("separation",7)
	var portrait:=TextureRect.new(); portrait.custom_minimum_size=Vector2(176,176); portrait.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	if hero:
		hero_sprite=portrait; portrait.name="HeroBattlePortrait"; portrait.texture=load(ART+String(GameState.CLASS_DATA[game.class_id].portrait))
	else:
		enemy_sprite=portrait; portrait.name="EnemyBattlePortrait"; portrait.texture=load(ART+"goblin_warrior_icon.png")
	var frame:=PanelContainer.new(); frame.custom_minimum_size=Vector2(184,184); frame.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; frame.add_theme_stylebox_override("panel",_style("#15130f","#946f47" if hero else "#875047",0,0,2)); frame.add_child(portrait); col.add_child(frame)
	var name:=_label("铁卫" if hero else "林地劫掠者",13,Color("#e1d1b7"),true); name.name="HeroBattleName" if hero else "EnemyBattleName"; name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; col.add_child(name)
	var bar:=ProgressBar.new(); bar.name="HeroHPBar" if hero else "EnemyHPBar"; bar.custom_minimum_size=Vector2(205,9); bar.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; bar.show_percentage=false; bar.max_value=100; bar.value=100; bar.add_theme_stylebox_override("background",_style("#472c29","#472c29",4)); bar.add_theme_stylebox_override("fill",_style("#b86457" if hero else "#ba6b5b","#b86457" if hero else "#ba6b5b",4));
	if hero: hp_bar=bar
	else: enemy_bar=bar
	col.add_child(bar)
	var hp_text:=_label("159 / 159",9,Color("#d5b4a0")); hp_text.name="HeroBattleHPText" if hero else "EnemyBattleHPText"; hp_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; col.add_child(hp_text)
	return col

func _build_battle_controls() -> Control:
	var p:=PanelContainer.new(); p.add_theme_stylebox_override("panel",_style("#24221e","#4b453b",0,0,1)); var row:=HBoxContainer.new(); row.custom_minimum_size.y=53; row.add_theme_constant_override("separation",12); p.add_child(_pad(row,11,6,11,6))
	var icon:=_texture("BrokenSword.png",42,42); icon.name="PrimarySkillIcon"; icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR; row.add_child(icon)
	var skill_col:=VBoxContainer.new(); skill_col.size_flags_horizontal=Control.SIZE_EXPAND_FILL; skill_col.add_child(_label("常用技艺",9,Color("#958974"))); var skill_name:=_label("断钢斩",13,Color("#e1d3bc"),true); skill_name.name="PrimarySkillName"; skill_col.add_child(skill_name); row.add_child(skill_col)
	skill_cooldown_label=_label("蓄势待发",9,Color("#c6a46c")); row.add_child(skill_cooldown_label)
	row.add_child(_button("回营整备",_on_rest)); var gold:=_label("+0 金",10,Color("#d9b96d")); gold.name="RunGold"; row.add_child(gold)
	return p

func _build_route_board() -> Control:
	var col:=VBoxContainer.new(); col.add_theme_constant_override("separation",7); col.add_child(_section_title("关卡路径选择","LEVEL ROUTE MAP")); col.add_child(_label("选择已开放的路径节点，查看分支与关卡入口。",10,Color("#908675")))
	route_board=Control.new(); route_board.name="RouteBoard"; route_board.custom_minimum_size.y=215; col.add_child(route_board)
	return col

func _build_field_log() -> Control:
	var col:=VBoxContainer.new(); col.name="FieldLog"; col.add_theme_constant_override("separation",6); col.add_child(_section_title("旅途札记","FIELD NOTES")); var scroll:=ScrollContainer.new(); scroll.custom_minimum_size.y=95; col.add_child(scroll); log_box=VBoxContainer.new(); log_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL; scroll.add_child(log_box); return col

func _build_inventory_page() -> Control:
	var page:=VBoxContainer.new(); page.name="Page_inventory"; page.visible=false; page.size_flags_horizontal=Control.SIZE_EXPAND_FILL; page.add_theme_constant_override("separation",10); page.add_child(_page_heading("装备与行囊","LOCAL INVENTORY · RARITY COLOUR")); page.add_child(_section_title("已装备","WORN EQUIPMENT"));
	inventory_grid=GridContainer.new(); inventory_grid.columns=2; inventory_grid.add_theme_constant_override("h_separation",8); inventory_grid.add_theme_constant_override("v_separation",8); page.add_child(inventory_grid)
	var row:=HBoxContainer.new(); row.add_child(_button("出售全部行囊物品",_on_sell_all)); row.add_child(_spacer()); row.add_child(_label("普通灰 · 精良绿 · 稀有蓝 · 史诗紫 · 传说金",9,Color("#c8b891"))); page.add_child(row); return page

func _build_skills_page() -> Control:
	var page:=VBoxContainer.new(); page.name="Page_skills"; page.visible=false; page.size_flags_horizontal=Control.SIZE_EXPAND_FILL; page.add_theme_constant_override("separation",9); page.add_child(_page_heading("技能列表与升级","CLASS SKILL TREE · ACTIVE & PASSIVE"));
	var top:=HBoxContainer.new(); top.add_child(_section_title("可用技能点","LEVEL-UP REWARDS")); top.add_child(_spacer()); var equipped:=_label("当前装备：断钢斩",10,Color("#c2a56e")); equipped.name="EquippedSkill"; top.add_child(equipped); var points:=_label("0",14,Color("#e0bf70"),true); points.name="SkillPoints"; top.add_child(points); page.add_child(top)
	page.add_child(_label("等级提升后获得技能点。可学习已解锁的新技能，或强化已掌握的招式。",10,Color("#988e7c")))
	skill_grid=GridContainer.new(); skill_grid.name="SkillGrid"; skill_grid.columns=2; skill_grid.add_theme_constant_override("h_separation",9); skill_grid.add_theme_constant_override("v_separation",9); page.add_child(skill_grid); return page

func _build_journal_sidebar() -> Control:
	var p:=PanelContainer.new(); p.name="JournalSidebar"; p.custom_minimum_size.x=250; p.add_theme_stylebox_override("panel",_style("#20201c","#484239",1)); var col:=VBoxContainer.new(); col.size_flags_vertical=Control.SIZE_EXPAND_FILL; col.add_theme_constant_override("separation",10); p.add_child(_pad(col,14,14,14,12));
	col.add_child(_section_title("远征记录","CHRONICLE"))
	var quest:=PanelContainer.new(); quest.name="QuestCard"; quest.add_theme_stylebox_override("panel",_style("#29261f","#675840",0,0,1)); var qc:=VBoxContainer.new(); qc.add_theme_constant_override("separation",6); quest.add_child(_pad(qc,10,9,10,9)); qc.add_child(_label("TODAY'S ERRAND",9,Color("#af8c5c"))); qc.add_child(_label("在荒野中立足",15,Color("#e4d4b6"),true)); qc.add_child(_label("击败生物，整备自己的行囊。",10,Color("#958b78"))); var progress:=_label("0 / 12",10,Color("#ddba70")); progress.name="QuestProgress"; qc.add_child(progress); var qbar:=ProgressBar.new(); qbar.name="QuestBar"; qbar.max_value=12; qbar.custom_minimum_size.y=7; qbar.show_percentage=false; qbar.add_theme_stylebox_override("background",_style("#484136","#484136",4)); qbar.add_theme_stylebox_override("fill",_style("#bc8d52","#bc8d52",4)); qc.add_child(qbar); col.add_child(quest)
	col.add_child(_section_title("最近发生","LATEST EVENTS")); var event:=_label("旅程正在开始。",10,Color("#b6a88f")); event.name="RecentEvent"; event.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; col.add_child(event)
	col.add_child(_section_title("旅程印记","RECORDS")); var kills:=_label("累计击败 · 0",10,Color("#b5a790")); kills.name="RecordKills"; col.add_child(kills); var elapsed:=_label("远征时长 · 00:00",10,Color("#b5a790")); elapsed.name="RecordElapsed"; col.add_child(elapsed)
	col.add_child(_spacer()); col.add_child(_label("「不必追赶黎明，前路自会渐渐明亮。」",12,Color("#b7a587"),true)); var footer:=_label("本地单机 · 无需联网",9,Color("#6f6a60")); footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; col.add_child(footer); return p

func _build_class_dialog() -> void:
	class_dialog=Window.new(); class_dialog.title="开始新的本地旅程"; class_dialog.size=Vector2i(520,430); class_dialog.visible=false; class_dialog.close_requested.connect(func(): class_dialog.hide()); main_layer.add_child(class_dialog)
	var col:=VBoxContainer.new(); col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); col.add_theme_constant_override("separation",9); var class_margin:=_pad(col,18,16,18,16); class_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); class_dialog.add_child(class_margin); col.add_child(_label("选择一位同行者",21,Color("#e7d6bb"),true)); col.add_child(_label("确认后会开启新的本地角色存档。",10,Color("#958b79")))
	for id in GameState.CLASS_DATA.keys():
		var hero:Dictionary=GameState.CLASS_DATA[id]; var row:=HBoxContainer.new(); row.add_child(_texture(hero.portrait,42,42)); var text:=_label("%s · HP %d · ATK %d" % [hero.name,hero.hp,hero.attack],11,Color("#d6c4a8")); text.size_flags_horizontal=Control.SIZE_EXPAND_FILL; row.add_child(text); row.add_child(_button("开始旅程",_confirm_new_game.bind(String(id)))); col.add_child(row)
	col.add_child(_button("取消",func():class_dialog.hide()))

func _build_settings_dialog() -> void:
	settings_dialog = Window.new()
	settings_dialog.name = "LocalSettingsDialog"
	settings_dialog.title = "本地游戏设置 · 沙盒模式"
	settings_dialog.size = Vector2i(920, 900)
	settings_dialog.min_size = Vector2i(780, 760)
	settings_dialog.visible = false
	settings_dialog.close_requested.connect(func(): settings_dialog.hide())
	main_layer.add_child(settings_dialog)
	var outer := VBoxContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("separation", 7)
	var settings_margin := _pad(outer, 18, 12, 18, 12)
	settings_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_dialog.add_child(settings_margin)
	outer.add_child(_label("本地玩法设置", 22, Color("#e7d6bb"), true))
	outer.add_child(_label("仅影响此设备的本地存档。没有账号、联网服务或排行榜。", 10, Color("#958b79")))
	var body := VBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 5)
	outer.add_child(body)
	body.add_child(_section_title("当前角色进度", "CURRENT CHARACTER · IMMEDIATE"))
	_add_current_slider(body, "current_level", "当前角色等级", 1, 100, game.level, "级")
	_add_current_slider(body, "current_skill_points", "当前可用技能点", 0, 999, game.level_points, "点")
	body.add_child(_section_title("新旅程预设", "NEW GAME STARTING VALUES"))
	_add_setting_slider(body, "starting_level", "初始等级", 1, 100, 1, "级", true)
	_add_setting_slider(body, "starting_skill_points", "初始技能点", 0, 999, 1, "点", true)
	body.add_child(_section_title("本地沙盒倍率", "GAMEPLAY MODIFIERS · IMMEDIATE"))
	_add_setting_slider(body, "drop_rate_multiplier", "装备掉落率（基础 24%，最高 100%）", 0, 10, 0.1, "×", false)
	_add_setting_slider(body, "attack_multiplier", "攻击倍率", 0.25, 10, 0.05, "×", false)
	_add_setting_slider(body, "xp_multiplier", "经验倍率", 0.1, 10, 0.1, "×", false)
	_add_setting_slider(body, "gold_multiplier", "金币倍率", 0, 10, 0.1, "×", false)
	var auto_row := HBoxContainer.new()
	auto_row.add_child(_label("高品质装备自动穿戴", 11, Color("#cdbb9c")))
	auto_row.add_child(_spacer())
	var toggle := CheckButton.new()
	toggle.name = "Setting_auto_equip"
	toggle.button_pressed = bool(game.settings.auto_equip)
	toggle.toggled.connect(func(value: bool):
		game.set_setting("auto_equip", value)
		game.save_local(profile_path)
	)
	auto_row.add_child(toggle)
	body.add_child(auto_row)
	active_settings_notice = _label("更改立即保存；等级与技能点预设在新旅程开始时应用。", 10, Color("#b49461"))
	active_settings_notice.name = "SettingsNotice"
	body.add_child(active_settings_notice)
	body.add_child(_section_title("本地测试工具", "LOCAL TEST CONTROLS"))
	var cheats := GridContainer.new()
	cheats.columns = 3
	cheats.add_theme_constant_override("h_separation", 7)
	cheats.add_theme_constant_override("v_separation", 5)
	cheats.add_child(_button("当前角色 +1 等级", _on_cheat.bind("level")))
	cheats.add_child(_button("增加 5 技能点", _on_cheat.bind("points")))
	cheats.add_child(_button("增加 1000 金币", _on_cheat.bind("gold")))
	cheats.add_child(_button("恢复满生命", _on_cheat.bind("heal")))
	cheats.add_child(_button("新旅程使用预设", _open_new_game))
	cheats.add_child(_button("恢复默认设置", _reset_settings))
	body.add_child(cheats)
	outer.add_child(_button("完成并关闭", func(): settings_dialog.hide()))

func _add_current_slider(parent: VBoxContainer, key: String, title: String, low: float, high: float, current: int, suffix: String) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 1)
	var header := HBoxContainer.new()
	header.add_child(_label(title, 11, Color("#cdbb9c")))
	header.add_child(_spacer())
	var value_label := _label("%d%s" % [current, suffix], 10, Color("#dfbf7d"))
	value_label.name = "CurrentValue_" + key
	header.add_child(value_label)
	row.add_child(header)
	var slider := HSlider.new()
	slider.name = "CurrentSlider_" + key
	slider.min_value = low
	slider.max_value = high
	slider.step = 1.0
	slider.value = current
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(_on_current_progress_changed.bind(key, suffix))
	row.add_child(slider)
	parent.add_child(row)

func _on_current_progress_changed(value: float, key: String, suffix: String) -> void:
	if syncing_settings_controls: return
	var amount := roundi(value)
	if key == "current_level": game.set_level_local(amount)
	elif key == "current_skill_points": game.set_skill_points_local(amount)
	_set_text("CurrentValue_" + key, "%d%s" % [amount, suffix])
	game.save_local(profile_path)
	_refresh_all()

func _add_setting_slider(parent:VBoxContainer,key:String,title:String,low:float,high:float,step:float,suffix:String,preset:bool)->void:
	var col:=VBoxContainer.new(); col.add_theme_constant_override("separation",1); var row:=HBoxContainer.new(); row.add_child(_label(title,11,Color("#cdbb9c"))); row.add_child(_spacer()); var val:=_label("",10,Color("#dfbf7d")); val.name="Value_"+key; row.add_child(val); col.add_child(row); var slider:=HSlider.new(); slider.name="Slider_"+key; slider.min_value=low; slider.max_value=high; slider.step=step; slider.value=float(game.settings.get(key,low)); slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL; slider.value_changed.connect(_on_setting_changed.bind(key,suffix,preset)); col.add_child(slider); parent.add_child(col); _set_text("Value_"+key,_setting_text(key,suffix,float(slider.value)))

func _on_setting_changed(value:float,key:String,suffix:String,preset:bool)->void:
	if syncing_settings_controls: return
	game.set_setting(key,value)
	_set_text("Value_"+key,_setting_text(key,suffix,value))
	active_settings_notice.text="本地设置已保存，当前角色立即生效。" if not preset else "预设已保存，仅在新旅程开始时应用。"
	game.save_local(profile_path); _refresh_all()

func _setting_text(key:String,suffix:String,value:float)->String:
	return "%d%s" % [roundi(value),suffix] if suffix in ["级","点"] else "%.2f%s" % [value,suffix]

func _open_settings()->void:
	settings_dialog.popup_centered()

func _open_new_game()->void:
	class_dialog.popup_centered()

func _on_rest()->void:
	var hp:int=int(game.hero_stats().max_hp); var cost:=maxi(4,roundi(maxf(0.0,float(hp)-float(game.combat.hp))*0.12))
	if game.combat.hp>=hp: game.add_log("英雄状态良好，无需休整。")
	elif game.gold<cost: game.add_log("休整需要 %d 金币；金币不足。" % cost)
	else: game.gold-=cost; game.combat.hp=hp; game.combat.enemy_hp=0.0; game.combat.cooldown=1.0; game.add_log("营地休整 · 生命恢复 · -%d 金币" % cost)
	game.save_local(profile_path); _refresh_all()

func _show_page(page:String)->void:
	current_page=page
	for key:String in main_pages:
		main_pages[key].visible=key==page
	var journal := _find_named("JournalSidebar") as Control
	if journal: journal.visible = page == "journey"
	for key:String in ["journey","inventory","skills"]:
		var nav:=_find_named("Nav_"+key) as Button
		if nav: nav.add_theme_color_override("font_color",Color("#e0bd73") if key==page else Color("#a29783"))
	_refresh_page()

func _refresh_page()->void:
	match current_page:
		"inventory":_refresh_inventory()
		"skills":_refresh_skills()
		"journey":_refresh_journey()

func _refresh_inventory()->void:
	if inventory_grid==null:return
	for child in inventory_grid.get_children():child.queue_free()
	for slot:String in game.get_equipment_slots():
		var item:Dictionary=game.equipment[slot]
		inventory_grid.add_child(_make_equipment_card(slot,item))
	for item:Dictionary in game.get_inventory_items_ordered():inventory_grid.add_child(_make_item_card(item))

func _refresh_skills()->void:
	if skill_grid==null:return
	for child in skill_grid.get_children():child.queue_free()
	for skill:Dictionary in game.get_skills():skill_grid.add_child(_make_skill_card(skill))
	_set_text("SkillPoints",str(game.level_points))
	_set_text("EquippedSkill", "当前装备：%s" % String(game._active_skill().name))

func _refresh_journey()->void:
	_refresh_routes(); _refresh_log()

func _refresh_log()->void:
	if log_box==null:return
	for child in log_box.get_children():child.queue_free()
	for entry:String in game.log_entries.slice(0,7):
		var l:=_label("·  "+entry,10,Color("#b9ae99")); l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; log_box.add_child(l)

func _refresh_routes()->void:
	if route_board==null:return
	for child in route_board.get_children():child.queue_free()
	var flow:=HFlowContainer.new(); flow.size_flags_horizontal=Control.SIZE_EXPAND_FILL; flow.add_theme_constant_override("h_separation",6); flow.add_theme_constant_override("v_separation",6)
	for node:Dictionary in game.get_route_nodes():flow.add_child(_route_node_button(node))
	route_board.add_child(flow)

func _route_node_button(node:Dictionary)->Button:
	var state_text: String="已抵达" if node.selected else "已开放" if node.unlocked else "等级未达"
	var b:=Button.new(); b.name="Route_"+String(node.id); b.text="%s\n%s · Lv.%d · %s" % [node.name,_route_kind_name(String(node.kind)),node.level,state_text]; b.custom_minimum_size=Vector2(165,58); b.size_flags_horizontal=Control.SIZE_EXPAND_FILL; b.disabled=not bool(node.unlocked); b.add_theme_font_size_override("font_size",10)
	var c:Color=Color("#dfb764") if node.selected else Color("#9fbd9b") if node.cleared else Color("#d4c5aa")
	b.add_theme_color_override("font_color",c); b.add_theme_stylebox_override("normal",_style("#282620",c.darkened(0.45),0,2,1)); b.add_theme_stylebox_override("hover",_style("#373127",c,0,2,1)); b.pressed.connect(_on_route_selected.bind(String(node.id))); return b

func _on_route_selected(id:String)->void:
	if game.select_route(id):game.save_local(profile_path);_refresh_all()

func _route_kind_name(kind:String)->String:
	return {"camp":"营地","path":"道路","battle":"战斗","elite":"精英关","gate":"区域入口","boss":"首领"}.get(kind,"事件")

func _make_skill_card(skill:Dictionary)->Control:
	var p:=PanelContainer.new(); p.custom_minimum_size=Vector2(340,118); var tint:Color=Color("#938564") if skill.type=="active" else Color("#608396"); p.add_theme_stylebox_override("panel",_style("#24221e",tint,0,0,1))
	var row:=HBoxContainer.new(); row.add_theme_constant_override("separation",9); p.add_child(_pad(row,8,7,8,7)); row.add_child(_texture(String(skill.icon),58,58)); var col:=VBoxContainer.new(); col.size_flags_horizontal=Control.SIZE_EXPAND_FILL; col.add_child(_label(String(skill.name),13,Color("#e4d4ba"),true)); col.add_child(_label("主动技能" if skill.type=="active" else "被动技能",9,Color("#b89c6a"))); var d:=_label(String(skill.description),9,Color("#968b78")); d.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; col.add_child(d); var rank:=int(skill.rank); var line:=_label("等级 %d · %s" % [rank,"已掌握" if rank>0 else "可学习"] if skill.unlocked else "需要等级 %d" % skill.unlock_level,9,Color("#d0b376")); col.add_child(line); row.add_child(col);	var actions:=VBoxContainer.new()
	var btn:=_button("强化" if rank>0 else "学习",_on_skill_pressed.bind(String(skill.id))); btn.disabled=not skill.unlocked or game.level_points<1 or rank>=10; actions.add_child(btn)
	if skill.type=="active":
		var equip:=_button("已装备" if String(game.combat.get("equipped_skill_id",""))==String(skill.id) else "装备",_on_skill_equip_pressed.bind(String(skill.id))); equip.disabled=not skill.unlocked; actions.add_child(equip)
	row.add_child(actions); return p

func _on_skill_pressed(id:String)->void:
	if game.upgrade_skill(id):game.save_local(profile_path);_refresh_all()

func _on_skill_equip_pressed(id:String)->void:
	if game.equip_skill(id):
		game.save_local(profile_path)
		_refresh_all()

func _make_equipment_card(slot:String,item:Dictionary)->Control:
	var panel:=PanelContainer.new()
	panel.custom_minimum_size=Vector2(255,70)
	panel.add_theme_stylebox_override("panel",_style("#23211d","#514a3c",0,0,1))
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",7)
	panel.add_child(_pad(row,6,5,6,5))
	row.add_child(_texture(String(item.get("icon",_slot_icon(slot))),48,48))
	var col:=VBoxContainer.new()
	col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	col.add_child(_label(_slot_name(slot),9,Color("#8c806d")))
	if item.is_empty():
		col.add_child(_label("未装备",11,Color("#c2b69e")))
	else:
		col.add_child(_rarity_label(String(item.name),String(item.rarity)))
		col.add_child(_label("%s · ATK %d / DEF %d" % [item.rarity_name,item.attack,item.defense],9,Color(item.rarity_color)))
		row.add_child(col)
		row.add_child(_button("卸下",_on_item_unequip.bind(slot)))
		return panel
	row.add_child(col)
	return panel

func _make_item_card(item:Dictionary)->Control:
	var p:=PanelContainer.new(); p.custom_minimum_size=Vector2(260,82); p.add_theme_stylebox_override("panel",_style("#211f1b",Color(item.rarity_color),0,0,2)); var row:=HBoxContainer.new(); row.add_theme_constant_override("separation",7); p.add_child(_pad(row,6,5,6,5)); var frame:=_texture(String(item.frame),52,52); row.add_child(frame); var art:=_texture(String(item.icon),34,34); art.position=Vector2(9,9); frame.add_child(art); var col:=VBoxContainer.new(); col.size_flags_horizontal=Control.SIZE_EXPAND_FILL; col.add_child(_rarity_label(String(item.name),String(item.rarity))); col.add_child(_label("攻 %d · 防 %d · 生命 %d" % [item.attack,item.defense,item.hp],8,Color("#bcb09b"))); col.add_child(_label("售价 %d 金币" % item.sell_value,8,Color("#9a8c72"))); row.add_child(col); var actions:=VBoxContainer.new(); actions.add_child(_button("穿戴",_on_item_action.bind(String(item.id),"equip"))); actions.add_child(_button("出售",_on_item_action.bind(String(item.id),"sell"))); row.add_child(actions); return p

func _rarity_label(text:String, rarity:String)->Label:
	var row:=Label.new()
	row.text=text
	var rarity_data:Dictionary=GameState.RARITIES.get(rarity,GameState.RARITIES["common"])
	row.add_theme_color_override("font_color",Color(rarity_data.color))
	row.add_theme_font_size_override("font_size",11)
	if font: row.add_theme_font_override("font",font)
	return row

func _on_item_unequip(slot:String)->void:
	var item:Dictionary=game.equipment.get(slot,{})
	if item.is_empty():return
	game.items.push_back(item); game.equipment[slot]={}; game.save_local(profile_path); _refresh_all()

func _on_item_action(item_id:String,action:String)->void:
	if action=="equip":game.equip_item(item_id)
	elif action=="sell":game.sell_item(item_id)
	game.save_local(profile_path); _refresh_all()

func _on_sell_all()->void:
	var total:=0
	for item:Dictionary in game.items:total+=int(item.sell_value)
	game.items.clear(); game.gold+=total; game.add_log("整理背包 · 获得 %d 金币" % total); game.save_local(profile_path); _refresh_all()

func _open_class_picker()->void:class_dialog.popup_centered()
func _on_class_pick(id:String)->void:class_dialog.set_meta("class_id",id); class_dialog.popup_centered()
func _confirm_new_game(id: String) -> void:
	var config: Dictionary = game.settings.duplicate(true)
	game.new_game(id, int(Time.get_unix_time_from_system()))
	game.settings = config
	game.apply_settings(true)
	game.save_local(profile_path)
	class_dialog.hide()
	_refresh_all()

func _on_cheat(action: String) -> void:
	match action:
		"level": game.add_xp_cheat(game.xp_next)
		"points": game.set_skill_points_local(game.level_points + 5)
		"gold": game.apply_shop_credit(1000)
		"heal": game.combat.hp = game.max_hp()
	game.save_local(profile_path)
	_refresh_all()

func _reset_settings()->void:
	game.reset_settings()
	game.save_local(profile_path)
	_refresh_all()

func _update_battle_effects()->void:
	if flash_layer==null:return
	flash_layer.color=Color(0.78,0.18,0.12,clampf(float(game.combat.hit_flash)*1.1,0.0,0.22))
	if hero_sprite: hero_sprite.modulate=Color(1.0,0.82,0.67) if game.combat.attack_serial>0 and int(game.combat.attack_serial)!=last_attack_serial else Color.WHITE

func _spawn_combat_feedback(skill_hit:bool)->void:
	if hero_sprite==null or enemy_sprite==null:return
	var home:=hero_sprite.position
	var tw:=create_tween(); tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_property(hero_sprite,"position:x",home.x+(55.0 if skill_hit else 31.0),0.11); tw.parallel().tween_property(enemy_sprite,"position:x",enemy_sprite.position.x+5.0,0.08); tw.tween_property(hero_sprite,"position:x",home.x,0.14)
	var enemy_home:=enemy_sprite.position
	var recoil:=create_tween(); recoil.tween_property(enemy_sprite,"position:x",enemy_home.x+8.0,0.06); recoil.tween_property(enemy_sprite,"position:x",enemy_home.x,0.13)
	_spawn_sparks(skill_hit)
	if skill_hit:
		var skill:=game._active_skill()
		var effect:Dictionary=_skill_effect_profile(String(skill.id))
		_spawn_flipbook(VFX+String(effect.atlas),int(effect.columns),int(effect.rows),float(effect.duration),Color(effect.tint),float(effect.size))
		_spawn_combat_streak(Color(effect.tint),true)
	else:
		var basic:Dictionary=_basic_attack_profile(game.class_id)
		_spawn_flipbook(VFX+String(basic.impact),int(basic.columns),int(basic.rows),float(basic.duration),Color(basic.tint),float(basic.size))
		_spawn_combat_streak(Color(basic.tint),false)

func _basic_attack_profile(class_id:String)->Dictionary:
	var profiles:Dictionary={
		"warrior":{"impact":"Impact_2x2.png","columns":2,"rows":2,"duration":0.24,"tint":"#f0d29a","size":170.0,"lunge":31.0},
		"mage":{"impact":"Light_7x7.png","columns":7,"rows":7,"duration":0.42,"tint":"#bca2ff","size":185.0,"lunge":24.0},
		"hunter":{"impact":"Light_Flame_7x7.png","columns":7,"rows":7,"duration":0.42,"tint":"#e7c875","size":165.0,"lunge":20.0},
		"monk":{"impact":"Nature_Explosion_6x6.png","columns":6,"rows":6,"duration":0.36,"tint":"#b6d59f","size":175.0,"lunge":36.0},
	}
	return profiles.get(class_id,profiles.warrior)

func _skill_effect_profile(skill_id:String)->Dictionary:
	var profiles:Dictionary={
		"power_strike":{"atlas":"Fire_Explosion_3_6x6.png","columns":6,"rows":6,"duration":0.48,"tint":"#f1d08a","size":210.0},
		"whirlwind":{"atlas":"Fire_6x6.png","columns":6,"rows":6,"duration":0.52,"tint":"#e7b86d","size":230.0},
		"shield_bash":{"atlas":"Nature_Explosion_6x6.png","columns":6,"rows":6,"duration":0.42,"tint":"#c0d1b0","size":190.0},
		"execution":{"atlas":"Impact_2x2.png","columns":2,"rows":2,"duration":0.28,"tint":"#f3c48d","size":205.0},
		"earthshatter":{"atlas":"Fire_Explosion_2_7x7.png","columns":7,"rows":7,"duration":0.72,"tint":"#e48b5b","size":265.0},
		"arc_bolt":{"atlas":"Light_7x7.png","columns":7,"rows":7,"duration":0.52,"tint":"#c8a7ff","size":190.0},
		"frost_nova":{"atlas":"Ice_5x5.png","columns":5,"rows":5,"duration":0.56,"tint":"#8edcff","size":245.0},
		"arcane_burst":{"atlas":"Arcane_Smoke_2_6x6.png","columns":6,"rows":6,"duration":0.62,"tint":"#bf92ff","size":240.0},
		"fire_ring":{"atlas":"Fire_Explosion_3_6x6.png","columns":6,"rows":6,"duration":0.58,"tint":"#ff9f50","size":235.0},
		"starfall":{"atlas":"Fire_Explosion_2_7x7.png","columns":7,"rows":7,"duration":0.75,"tint":"#ffca69","size":270.0},
		"quick_shot":{"atlas":"Light_Flame_7x7.png","columns":7,"rows":7,"duration":0.38,"tint":"#f0cf7b","size":160.0},
		"explosive_arrow":{"atlas":"Fire_Explosion_3_6x6.png","columns":6,"rows":6,"duration":0.54,"tint":"#ff9c4d","size":220.0},
		"frost_trap":{"atlas":"Ice_5x5.png","columns":5,"rows":5,"duration":0.52,"tint":"#8bdcff","size":190.0},
		"volley":{"atlas":"Fire_6x6.png","columns":6,"rows":6,"duration":0.48,"tint":"#e8bc6d","size":220.0},
		"phantom_arrow":{"atlas":"Arcane_Smoke_2_6x6.png","columns":6,"rows":6,"duration":0.56,"tint":"#bf9aff","size":210.0},
		"healing_palm":{"atlas":"Nature_Explosion_6x6.png","columns":6,"rows":6,"duration":0.46,"tint":"#9fe0a3","size":205.0},
		"thunder_fist":{"atlas":"Light_Flame_7x7.png","columns":7,"rows":7,"duration":0.48,"tint":"#a8dfff","size":205.0},
		"roundhouse":{"atlas":"Fire_6x6.png","columns":6,"rows":6,"duration":0.5,"tint":"#f1bd70","size":225.0},
		"skyfall_kick":{"atlas":"Fire_Explosion_2_7x7.png","columns":7,"rows":7,"duration":0.7,"tint":"#eaa873","size":260.0},
	}
	return profiles.get(skill_id,{"atlas":"Impact_2x2.png","columns":2,"rows":2,"duration":0.3,"tint":"#f0d29a","size":180.0})

func _spawn_combat_streak(color:Color,skill_hit:bool)->void:
	if stage_effects==null:return
	var line:=Line2D.new()
	line.width=7.0 if skill_hit else 4.0
	line.default_color=color
	line.antialiased=true
	var center:=stage_effects.size*Vector2(0.68,0.5)
	var start:=center+Vector2(-70.0,-45.0 if skill_hit else -28.0)
	line.points=PackedVector2Array([start,center+Vector2(-15.0,10.0),center+Vector2(70.0,35.0 if skill_hit else 25.0)])
	line.modulate.a=0.0
	stage_effects.add_child(line)
	var tw:=create_tween()
	tw.tween_property(line,"modulate:a",0.95,0.04)
	tw.tween_property(line,"modulate:a",0.0,0.22 if skill_hit else 0.14)
	tw.tween_callback(line.queue_free)

func _spawn_sparks(skill_hit:bool)->void:
	if stage_effects==null:return
	var center:=stage_effects.size*Vector2(0.68,0.52)
	for i in (15 if skill_hit else 8):
		var p:=ColorRect.new(); p.color=Color("#f2ce78") if skill_hit else Color("#e6ddd0"); p.size=Vector2(randf_range(3,7),randf_range(3,7)); p.position=center+Vector2(randf_range(-12,12),randf_range(-10,10)); p.mouse_filter=Control.MOUSE_FILTER_IGNORE; stage_effects.add_child(p); var angle:=randf()*TAU; var dest:=p.position+Vector2(cos(angle),sin(angle))*randf_range(30,85); var t:=create_tween(); t.set_parallel(true); t.tween_property(p,"position",dest,0.36); t.tween_property(p,"modulate:a",0.0,0.3); t.chain().tween_callback(p.queue_free)

func _spawn_flipbook(path:String,columns:int,rows:int,duration:float,tint:Color,size:float=240.0)->void:
	if not ResourceLoader.exists(path) or stage_effects==null:return
	var sheet:=load(path) as Texture2D
	var frame_w:=sheet.get_width()/columns; var frame_h:=sheet.get_height()/rows
	var atlas:=AtlasTexture.new(); atlas.atlas=sheet; atlas.region=Rect2(0,0,frame_w,frame_h)
	var sprite:=TextureRect.new(); sprite.texture=atlas; sprite.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; sprite.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT; sprite.custom_minimum_size=Vector2(size,size); sprite.size=Vector2(size,size); sprite.position=stage_effects.size*Vector2(0.68,0.30)-Vector2(size*0.5,0); sprite.modulate=tint; sprite.mouse_filter=Control.MOUSE_FILTER_IGNORE; stage_effects.add_child(sprite)
	var frames:=columns*rows; var tween:=create_tween(); tween.tween_method(func(frame:int):atlas.region=Rect2(Vector2((frame%columns)*frame_w,(frame/columns)*frame_h),Vector2(frame_w,frame_h)),0,frames-1,duration).set_trans(Tween.TRANS_LINEAR); tween.tween_callback(sprite.queue_free)

func _roman(value:int)->String:
	var v:Variant=["","Ⅰ","Ⅱ","Ⅲ","Ⅳ","Ⅴ","Ⅵ","Ⅶ","Ⅷ","Ⅸ","Ⅹ"]
	return String(v[mini(maxi(value,0),10)])

func _zone_description(id:String)->String:
	return String({"greenwood":"薄雾低垂，古木间有脚步声应和。","frostfall":"冷风穿过霜枝，雪原深处亮起幽蓝微光。","sunscar":"砂砾滚烫，远处的影子正缓缓逼近。","emberfall":"灰烬覆满石阶，黑暗深处有烈焰呼吸。"}.get(id,""))

func _refresh_all() -> void:
	_refresh_header()
	_update_hud_live()
	_refresh_page()
	_sync_settings_sliders()
	if main_layer != null:
		for id in GameState.CLASS_DATA:
			var button := _find_named("Class_" + String(id)) as Button
			if button:
				button.modulate = Color("#dfb764") if String(id) == game.class_id else Color.WHITE

func _sync_settings_sliders() -> void:
	if settings_dialog == null or not is_instance_valid(settings_dialog): return
	syncing_settings_controls = true
	var current_level := _find_named("CurrentSlider_current_level") as HSlider
	var current_points := _find_named("CurrentSlider_current_skill_points") as HSlider
	if current_level:
		current_level.value = game.level
		_set_text("CurrentValue_current_level", "%d级" % game.level)
	if current_points:
		current_points.value = game.level_points
		_set_text("CurrentValue_current_skill_points", "%d点" % game.level_points)
	for key: String in ["starting_level", "starting_skill_points", "drop_rate_multiplier", "attack_multiplier", "xp_multiplier", "gold_multiplier"]:
		var slider := _find_named("Slider_" + key) as HSlider
		if slider:
			slider.value = float(game.settings.get(key, slider.value))
			var suffix := "级" if key == "starting_level" else "点" if key == "starting_skill_points" else "×"
			_set_text("Value_" + key, _setting_text(key, suffix, float(slider.value)))
	var auto_toggle := _find_named("Setting_auto_equip") as CheckButton
	if auto_toggle: auto_toggle.button_pressed = bool(game.settings.auto_equip)
	syncing_settings_controls = false

func _refresh_header() -> void:
	var hero: Dictionary = GameState.CLASS_DATA[game.class_id]
	_set_texture("HeroPortrait", ART + String(hero.portrait))
	_set_text("HeroName", String(hero.name))
	_set_text("HeroClass", String(hero.latin))
	_set_text("LevelText", "LV. %d" % game.level)
	_set_text("XPText", "%d / %d XP" % [game.xp, game.xp_next])
	var xpbar := _find_named("XPBar") as ProgressBar
	if xpbar:
		xpbar.max_value = maxf(1.0, float(game.xp_next))
		xpbar.value = game.xp
	_set_text("GoldValue", _format_number(game.gold))
	var stats: Dictionary = game.hero_stats()
	_set_text("AttackValue", str(stats.attack))
	_set_text("DefenseValue", str(stats.defense))
	_set_text("SpeedValue", "%.2f" % float(stats.speed))
	_set_text("SaveStatus", "本地存档 · 已保存")
	_set_text("Chapter", "CHAPTER %d · %s" % [GameState.ZONES.find(game.get_current_zone()) + 1, String(game.get_current_zone().latin)])
	_set_text("ZoneTitle", String(game.get_current_zone().name))
	_set_text("ZoneDanger", "危险等级 · %s" % _roman(int(game.get_current_zone().min_level)))
	_set_text("ZoneDescription", _zone_description(String(game.get_current_zone().id)))
	_set_texture("StageBackground", ART + String(game.get_current_zone().background))
	_set_text("StageLocation", String(game.get_current_zone().latin))
	_set_text("HeroBattleName", String(hero.name))
	_set_texture("HeroBattlePortrait", ART + String(hero.portrait))
	var active: Dictionary = game.combat
	_set_text("EnemyBattleName", String(active.get("enemy_name", "雾中来客")))
	_set_texture("EnemyBattlePortrait", ART + String(active.get("enemy_icon", game.get_current_zone().icon)))
	_set_text("KillCount", "战绩 %d" % int(active.kill_count))
	_set_text("RunGold", "+%d 金" % maxi(0, game.gold - 35))
	_set_text("PrimarySkillName", String(game._active_skill().name))
	_set_texture("PrimarySkillIcon", ART + String(game._active_skill().icon))
	_set_text("QuestProgress", "%d / 12" % mini(12, int(active.kill_count)))
	var quest_bar := _find_named("QuestBar") as ProgressBar
	if quest_bar: quest_bar.value = mini(12, int(active.kill_count))
	_set_text("RecentEvent", String(game.log_entries[0]) if not game.log_entries.is_empty() else "旅程正在开始。")
	_set_text("RecordKills", "累计击败 · %d" % int(active.kill_count))
	_set_text("RecordElapsed", "远征时长 · %s" % _format_time(float(active.elapsed)))
	var home_hp: int = int(stats.max_hp)
	_set_text("HPText", "%d / %d" % [roundi(float(active.hp)), home_hp])
	_set_text("HeroBattleHPText", "%d / %d" % [roundi(float(active.hp)), home_hp])
	if hp_bar:
		hp_bar.max_value = home_hp
		hp_bar.value = clampf(float(active.hp), 0.0, float(home_hp))
	if enemy_bar:
		enemy_bar.max_value = maxf(1.0, float(active.enemy_max_hp))
		enemy_bar.value = clampf(float(active.enemy_hp), 0.0, float(enemy_bar.max_value))
	_set_text("EnemyBattleHPText", "%d / %d" % [roundi(float(active.enemy_hp)), roundi(float(active.enemy_max_hp))])
	_update_battle_effects()
	if route_board: _refresh_routes()

func _update_hud_live() -> void:
	if main_layer == null: return
	var active: Dictionary = game.combat
	if hp_bar:
		hp_bar.value = clampf(float(active.hp), 0.0, hp_bar.max_value)
	if enemy_bar:
		enemy_bar.value = clampf(float(active.enemy_hp), 0.0, enemy_bar.max_value)
	_set_text("HPText", "%d / %d" % [roundi(float(active.hp)), roundi(float(game.hero_stats().max_hp))])
	_set_text("HeroBattleHPText", "%d / %d" % [roundi(float(active.hp)), roundi(float(game.hero_stats().max_hp))])
	_set_text("EnemyBattleHPText", "%d / %d" % [roundi(float(active.enemy_hp)), roundi(float(active.enemy_max_hp))])
	_set_text("KillCount", "战绩 %d" % int(active.kill_count))
	_set_text("RecordKills", "累计击败 · %d" % int(active.kill_count))
	_set_text("RecordElapsed", "远征时长 · %s" % _format_time(float(active.elapsed)))
	_set_text("RecentEvent", String(game.log_entries[0]) if not game.log_entries.is_empty() else "旅程正在开始。")
	_set_text("QuestProgress", "%d / 12" % mini(12, int(active.kill_count)))
	var quest_bar := _find_named("QuestBar") as ProgressBar
	if quest_bar: quest_bar.value = mini(12, int(active.kill_count))
	if skill_cooldown_label:
		skill_cooldown_label.text = "蓄势待发" if float(active.skill_cooldown) <= 0.0 else "%.1f 秒" % float(active.skill_cooldown)
	if travel_progress_bar:
		travel_progress_bar.value = float(active.get("travel_progress", 1.0)) * 100.0
		travel_progress_bar.visible = String(active.get("phase", "battle")) == "travel"
	if travel_status_label:
		travel_status_label.visible = String(active.get("phase", "battle")) == "travel"
		travel_status_label.text = "正在前往遭遇地点…  %.0f%%" % (float(active.get("travel_progress", 0.0)) * 100.0)
	_update_battle_effects()

func _update_encounter_motion() -> void:
	if hero_sprite == null or enemy_sprite == null: return
	var phase := String(game.combat.get("phase", "battle"))
	if phase == "travel":
		var progress := clampf(float(game.combat.get("travel_progress", 0.0)), 0.0, 1.0)
		hero_sprite.position.x = lerpf(-92.0, 0.0, progress)
		enemy_sprite.position.x = 96.0
		hero_sprite.modulate = Color(1.0, 1.0, 1.0, 0.72 + progress * 0.28)
		enemy_sprite.modulate = Color(1.0, 1.0, 1.0, 0.25 + progress * 0.75)
	else:
		hero_sprite.modulate = Color.WHITE
		enemy_sprite.modulate = Color.WHITE

func _set_text(node_name: String, value: String) -> void:
	var node := _find_named(node_name)
	if node is Label: node.text = value
	elif node is Button: node.text = value

func _set_texture(node_name: String, path: String) -> void:
	var node := _find_named(node_name)
	if node is TextureRect and ResourceLoader.exists(path):
		node.texture = load(path)

func _find_named(node_name: String) -> Node:
	if main_layer == null: return null
	return main_layer.find_child(node_name, true, false)

func _section_title(title: String, latin: String = "") -> Control:
	var row := HBoxContainer.new()
	row.add_child(_label(title, 13, Color("#d8c8ad"), true))
	row.add_child(_spacer())
	if latin != "": row.add_child(_label(latin, 8, Color("#887c67")))
	return row

func _page_heading(title: String, subtitle: String) -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.add_child(_label(subtitle, 9, Color("#a0825b")))
	col.add_child(_label(title, 25, Color("#e4d6bf"), true))
	return col

func _on_window_resized() -> void:
	if route_board != null: _refresh_routes()

func _format_duration(seconds: float) -> String:
	var total := int(seconds)
	return "%02d 小时 %02d 分钟" % [total / 3600, (total % 3600) / 60]

func _slot_name(slot:String)->String:
	return String({"weapon":"武器","armor":"护甲","helm":"头盔","ring":"戒指"}.get(slot,slot))
func _slot_icon(slot:String)->String:
	return String({"weapon":"icon_bg_weapon.png","armor":"icon_bg_chest.png","helm":"icon_bg_helm.png","ring":"icon_bg_ring.png"}.get(slot,"BrokenSword.png"))
func _format_time(seconds:float)->String:
	var n:=int(seconds); return "%02d:%02d" % [n/60,n%60]
func _format_number(value:int)->String:
	var s:=str(value)
	var out:=""
	for i in s.length():
		if i>0 and (s.length()-i)%3==0: out+="," 
		out+=s[i]
	return out

func _style(bg:Variant,border:Variant,radius:int=0,padding:int=0,border_width:int=0)->StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color(bg) if bg is String else bg
	s.border_color=Color(border) if border is String else border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(padding)
	return s
func _label(text:String,size:int=12,color:Color=Color("#d8ceba"),bold:bool=false)->Label:
	var l:=Label.new()
	l.text=text
	l.add_theme_color_override("font_color",color)
	l.add_theme_font_size_override("font_size",size)
	if font: l.add_theme_font_override("font",font)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	return l
func _button(text:String,action:Callable)->Button:
	var b:=Button.new()
	b.text=text
	b.focus_mode=Control.FOCUS_ALL
	b.add_theme_color_override("font_color",Color("#d9cfbd"))
	b.add_theme_color_override("font_hover_color",Color("#f2d49a"))
	b.add_theme_font_size_override("font_size",11)
	b.add_theme_stylebox_override("normal",_style("#2c2a25","#4d483e",2,3,1))
	b.add_theme_stylebox_override("hover",_style("#383127","#9e7b4f",2,3,1))
	b.add_theme_stylebox_override("pressed",_style("#28241e","#be9257",2,3,1))
	b.add_theme_stylebox_override("disabled",_style("#211f1c","#39352d",2,3,1))
	b.pressed.connect(action)
	return b
func _texture(file:String,w:float,h:float)->TextureRect:
	var t:=TextureRect.new()
	t.custom_minimum_size=Vector2(w,h)
	t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var path:=ART+file
	if ResourceLoader.exists(path): t.texture=load(path)
	return t
func _pad(node:Control,left:int,top:int,right:int,bottom:int)->MarginContainer:
	var m:=MarginContainer.new(); m.add_theme_constant_override("margin_left",left); m.add_theme_constant_override("margin_top",top); m.add_theme_constant_override("margin_right",right); m.add_theme_constant_override("margin_bottom",bottom); m.add_child(node); return m
func _spacer()->Control:
	var s:=Control.new(); s.size_flags_horizontal=Control.SIZE_EXPAND_FILL; return s
