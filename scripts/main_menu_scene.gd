extends Node2D

@onready var main_menu: Control = $MainMenu
@onready var level_select: Control = $LevelSelect
@onready var options: Control = $Options
@onready var cover: ColorRect = $Cover
@onready var scene_cover: ColorRect = $SceneCover
@onready var water: TileMapLayer = $WaterFront

@onready var sounds: Node2D = $Sounds
@onready var theme: AudioStreamPlayer2D = $Sounds/Theme
@onready var splash: AudioStreamPlayer2D = $Sounds/Splash

var level: String

func _ready() -> void:
	$Eta.play("cling")
	theme.play()
	
	var tween = create_tween()
	tween.tween_property(scene_cover, "color", Color(0, 0, 0, 0), 1.5)
	$IntroCoverTimer.start()

func _process(_delta: float) -> void:
	pass

func reset() -> void:
	show_cover(false)
	var options_tween = create_tween()
	options_tween.tween_property(options, "position", Vector2(get_viewport_rect().size.x, 0), 1.0).set_trans(Tween.TRANS_EXPO)
	var level_tween = create_tween()
	level_tween.tween_property(level_select, "position", Vector2(get_viewport_rect().size.x, 0), 1.0).set_trans(Tween.TRANS_EXPO)
	var menu_tween = create_tween()
	menu_tween.tween_property(main_menu, "position", global_position, 1.0).set_trans(Tween.TRANS_EXPO)

func summon_levels() -> void:
	show_cover(true)
	move_main_menu()
	level_select.update()
	var levels_tween = create_tween()
	levels_tween.tween_property(level_select, "position", global_position, 1.0).set_trans(Tween.TRANS_EXPO)

func summon_options() -> void:
	show_cover(true)
	move_main_menu()
	var options_tween = create_tween()
	options_tween.tween_property(options, "position", global_position, 1.0).set_trans(Tween.TRANS_EXPO)

func move_main_menu() -> void:
	var menu_tween = create_tween()
	menu_tween.tween_property(main_menu, "position", Vector2(-get_viewport_rect().size.x, 0), 1.0).set_trans(Tween.TRANS_EXPO)

func show_cover(toggle: bool) -> void:
	var cover_tween = create_tween()
	if toggle:
		cover_tween.tween_property(cover, "color", Color(0, 0, 0, 0.5), 1)
	else:
		cover_tween.tween_property(cover, "color", Color(0, 0, 0, 0), 1)

func cover_scene(level_name: String) -> void:
	splash.play()
	
	var vol_tween = create_tween()
	
	for sound in sounds.get_children():
		if sound is AudioStreamPlayer2D:
			vol_tween.tween_property(sound, "volume_linear", 0, 1.0)
	
	scene_cover.show()
	level = level_name
	
	var cover_tween = create_tween()
	cover_tween.tween_property(scene_cover, "color", Color(0, 0, 0, 1.0), 3.5)
	var water_tween = create_tween()
	water_tween.tween_property(water, "global_position:y", 0, 2.0).set_trans(Tween.TRANS_SPRING)
	
	$TransitTimer.start()

func _on_transit_timer_timeout() -> void:
	if level != "quit":
		get_tree().change_scene_to_file("res://scenes/" + level + ".tscn")
	else:
		get_tree().quit()

func _on_intro_cover_timer_timeout() -> void:
	scene_cover.hide()
