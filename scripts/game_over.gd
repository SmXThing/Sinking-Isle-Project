extends Node2D

@onready var HUD: Control = $HUD
@onready var backdrop: ColorRect = $Backdrop
@onready var cover: ColorRect = $Cover

var transit_mode: String

func _ready() -> void:
	cover.hide()
	backdrop.hide()
	HUD.global_position.y = -(get_viewport_rect().size.y)

func trigger() -> void:
	backdrop.show()
	var slide_tween = create_tween()
	slide_tween.tween_property(HUD, "global_position:y", 0, 2.5).set_trans(Tween.TRANS_EXPO)
	var fade_tween = create_tween()
	fade_tween.tween_property(backdrop, "color", Color(0, 0, 0, 0.7), 1.0)

func _on_restart_pressed() -> void:
	$Click.play()
	transit_mode = "restart"
	cover_screen()
	$TransitTimer.start()

func _on_main_menu_pressed() -> void:
	$Click.play()
	transit_mode = "menu"
	cover_screen()
	$TransitTimer.start()

func cover_screen() -> void:
	cover.show()
	var tween = create_tween()
	tween.tween_property(cover, "color", Color(0, 0, 0, 1), 2.5)
	get_node_or_null("/root/Level").fade_music(0)

func scene_transit() -> void:
	if transit_mode == "restart":
		get_tree().reload_current_scene()
	elif transit_mode == "menu":
		get_tree().change_scene_to_file("res://scenes/MainMenuScene.tscn")

func _on_transit_timer_timeout() -> void:
	scene_transit()
