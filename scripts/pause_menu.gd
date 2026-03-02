extends Control

@onready var GUI: Marker2D = $GUIMarker
@onready var water: TileMapLayer = $Water
@onready var backdrop: ColorRect = $Backdrop
@onready var cover: ColorRect = $Cover
@onready var timer: Timer = $TransitTimer

var transit_mode: String

func _ready() -> void:
	backdrop.hide()
	cover.hide()
	GUI.global_position.y = -(get_viewport_rect().size.y)
	water.global_position.y = get_viewport_rect().size.y + 24

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ESC"):
		if get_tree().paused:
			resume()
		elif !get_tree().paused && get_owner().can_pause():
			pause()

func pause():
	$BackdropHide.stop()
	backdrop.show()
	var tween = create_tween()
	tween.tween_property(backdrop, "color", Color(0, 0, 0, 0.7), 1.0)
	
	move_GUI("down")
	get_tree().paused = true
	
func resume():
	$BackdropHide.start()
	var tween = create_tween()
	tween.tween_property(backdrop, "color", Color(0, 0, 0, 0), 1.0)
	globals.save_game()
	move_GUI("up")
	get_tree().paused = false

func _on_resume_pressed() -> void:
	$Click.play()
	resume()

func _on_exit_pressed() -> void:
	$Click.play()
	exit_to_main_menu()

func exit_to_main_menu():
	transit_mode = "quit"
	get_tree().paused = false
	cover_screen()

func _on_restart_pressed() -> void:
	restart()

func restart() -> void:
	transit_mode = "restart"
	get_tree().paused = false
	cover_screen()

func _on_options_button_pressed() -> void:
	$Click.play()
	move_GUI("left")

func reset() -> void:
	move_GUI("right")

func move_GUI(dir: String) -> void:
	var tween = create_tween()
	if dir == "left":
		tween.tween_property(GUI, "global_position:x", -(get_viewport_rect().size.x), 1.0).set_trans(Tween.TRANS_EXPO)
	elif dir == "right":
		tween.tween_property(GUI, "global_position:x", 0, 1.0).set_trans(Tween.TRANS_EXPO)
	elif dir == "up":
		tween.tween_property(GUI, "global_position:y", -(get_viewport_rect().size.y), 1.0).set_trans(Tween.TRANS_EXPO)
	elif dir == "down":
		tween.tween_property(GUI, "global_position:y", 0, 1.0).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

func reset_pos() -> void:
	GUI.global_position = Vector2(0, -(get_viewport_rect().size.y))

func cover_screen() -> void:
	cover.show()
	var water_tween = create_tween()
	var cover_tween = create_tween()
	
	water_tween.tween_property(water, "global_position:y", 0, 2.0).set_trans(Tween.TRANS_SPRING)
	cover_tween.tween_property(cover, "color", Color(0, 0, 0, 1), 2.0)
	
	timer.start()

func transit() -> void:
	if transit_mode == "restart":
		get_tree().reload_current_scene()
	elif transit_mode == "quit":
		get_tree().change_scene_to_file("res://scenes/MainMenuScene.tscn")

func _on_transit_timer_timeout() -> void:
	transit()

func _on_backdrop_hide_timeout() -> void:
	backdrop.hide()
