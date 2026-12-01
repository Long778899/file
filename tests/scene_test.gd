extends SceneTree

const MainScript = preload("res://scripts/main.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var test_profile := "user://scene_test_profile.json"
	if FileAccess.file_exists(test_profile):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_profile))
	var main := Node2D.new()
	main.set_script(MainScript)
	main.set("profile_path", test_profile)
	root.add_child(main)
	await process_frame
	var errors: Array[String] = []
	_check(main.game.level == 1, "main scene initializes local hero", errors)
	_check(main._find_named("LocalSettingsDialog") != null, "settings dialog is built", errors)
	_check(main._find_named("CurrentSlider_current_level") != null, "current level setting control exists", errors)
	_check(main._find_named("Slider_attack_multiplier") != null, "attack multiplier setting exists", errors)
	_check(main._find_named("Slider_drop_rate_multiplier") != null, "equipment drop setting exists", errors)
	_check(main._find_named("Slider_starting_skill_points") != null, "new-game skill point setting exists", errors)
	_check(not main.settings_dialog.visible, "settings dialog does not obscure startup screen", errors)
	_check(not main.class_dialog.visible, "new-game dialog does not obscure startup screen", errors)
	main._open_settings()
	await process_frame
	_check(main.settings_dialog.visible, "settings button opens settings dialog", errors)
	var level_slider := main._find_named("CurrentSlider_current_level") as HSlider
	_check(level_slider != null and level_slider.size.x > 400.0, "current-level slider is laid out in the settings window", errors)
	main._on_setting_changed(4.0, "attack_multiplier", "×", false)
	_check(main.game.settings.attack_multiplier == 4.0, "attack slider updates combat modifier", errors)
	main._on_setting_changed(10.0, "drop_rate_multiplier", "×", false)
	_check(is_equal_approx(main.game.get_drop_chance(), 1.0), "drop-rate slider caps at 100 percent", errors)
	main._on_current_progress_changed(12.0, "current_level", "级")
	_check(main.game.level == 12, "current level slider updates active hero", errors)
	main._on_current_progress_changed(31.0, "current_skill_points", "点")
	_check(main.game.level_points == 31, "current skill point slider updates active hero", errors)
	_check(FileAccess.file_exists(test_profile), "settings changes persist in local file", errors)
	var reloaded := MainScript.GameState.new()
	_check(reloaded.load_local(test_profile), "local settings save reloads", errors)
	_check(reloaded.level == 12, "current level survives reload", errors)
	_check(reloaded.level_points == 31, "current skill points survive reload", errors)
	_check(reloaded.settings.attack_multiplier == 4.0, "attack multiplier survives reload", errors)
	_check(reloaded.settings.drop_rate_multiplier == 10.0, "drop rate survives reload", errors)
	main._reset_settings()
	_check(main.game.settings.attack_multiplier == 1.0, "reset restores default attack multiplier", errors)
	_check(main.game.settings.drop_rate_multiplier == 1.0, "reset restores default drop multiplier", errors)
	_check(is_equal_approx((main._find_named("Slider_attack_multiplier") as HSlider).value, 1.0), "reset updates visible attack slider", errors)
	main._show_page("inventory")
	_check(main.main_pages.inventory.visible, "inventory navigation changes page", errors)
	main._show_page("skills")
	_check(main.main_pages.skills.visible, "skills navigation changes page", errors)
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_profile))
	if errors.is_empty():
		print("ALL SCENE INTEGRATION TESTS PASSED")
		quit(0)
	else:
		for error: String in errors: printerr("FAIL: ", error)
		quit(1)

func _check(condition: bool, message: String, errors: Array[String]) -> void:
	if condition:
		print("PASS: ", message)
	else:
		errors.append(message)
