extends SceneTree
const MainScript = preload("res://scripts/main.gd")
func _initialize() -> void: call_deferred("_capture")
func _capture() -> void:
	var main := Node2D.new()
	main.set_script(MainScript)
	main.set("profile_path", "user://visual_capture_profile.json")
	root.add_child(main)
	for i in 5: await process_frame
	await create_timer(0.3).timeout
	var image := root.get_texture().get_image()
	image.save_png("res://build/main-screen.png")
	main._open_settings()
	for i in 5: await process_frame
	await create_timer(0.4).timeout
	image = root.get_texture().get_image()
	image.save_png("res://build/settings-screen.png")
	var dialog: Window = main.settings_dialog
	print("settings dialog rect=", dialog.get_contents_minimum_size(), " visible=", dialog.visible)
	print("controls: ", ["CurrentSlider_current_level", "CurrentSlider_current_skill_points", "Slider_starting_level", "Slider_starting_skill_points", "Slider_drop_rate_multiplier", "Slider_attack_multiplier", "Slider_xp_multiplier", "Slider_gold_multiplier", "Setting_auto_equip"].map(func(n): return [n, main._find_named(n) != null, (main._find_named(n) as Control).get_global_rect() if main._find_named(n) is Control else Rect2()]))
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://visual_capture_profile.json"))
	quit(0)
