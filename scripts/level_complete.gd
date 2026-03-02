extends Control

@onready var interface: TextureRect = $UI
@onready var star_1: Sprite2D = $UI/LStar
@onready var star_2: Sprite2D = $UI/MStar
@onready var star_3: Sprite2D = $UI/RStar
@onready var time_label: Label = $UI/Labels/Time
@onready var enemy_label: Label = $UI/Labels/Enemies
@onready var no_hit_label: Label = $UI/Labels/NoHit
@onready var timer: Timer = $TriggerTimer
@onready var star_timer: Timer = $StarTimer
@onready var cover: ColorRect = $Cover

var time_limit: String

var stars: Array
var flags: Dictionary = {
	"time": false,
	"enemies": false,
	"no_hit": false
}
var messages: Array = []
var stars_acquired: int = 0
var index: int = 0

var transit_mode: String

func _ready() -> void:
	cover.hide()
	interface.global_position.y = -(get_viewport_rect().size.y)
	
	stars = [star_1, star_2, star_3]
	
	star_1.hide()
	star_2.hide()
	star_3.hide()

func trigger_end() -> void:
	time_label.text += time_limit
	
	var tween = create_tween()
	tween.tween_property(interface, "global_position:y", 8, 2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	
	for flag in flags.keys():
		if flags[flag]:
			if flag == "time":
				messages.append(time_label)
			elif flag == "enemies":
				messages.append(enemy_label)
			elif flag == "no_hit":
				messages.append(no_hit_label)
			stars_acquired += 1
	
	if get_owner().level_num == 1:
		if stars_acquired > globals.level_1_stars:
			globals.level_1_stars = stars_acquired
			globals.save_game()
	elif get_owner().level_num == 2:
		if stars_acquired > globals.level_2_stars:
			globals.level_2_stars = stars_acquired
			globals.save_game()
	
	timer.start()

func trigger_flag(flag: String) -> void:
	if flag in flags.keys():
		flags[flag] = true

func trigger_star(star: Sprite2D) -> void:
	$Star.play()
	star.show()
	
	var flash_tween = create_tween()
	var scale_tween = create_tween()
	
	star.scale = Vector2(1.2, 1.2)
	star.modulate = Color(10, 10, 10, 1)
	
	flash_tween.tween_property(star, "modulate", Color(1, 1, 1, 1), 0.5)
	scale_tween.tween_property(star, "scale", Vector2(1, 1), 1.0).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

func flash_text(text: Label) -> void:
	text.modulate = Color(0.0, 0.966, 0.376)
	
	var tween = create_tween()
	tween.tween_property(text, "modulate", Color(1, 1, 1, 1), 1.0)

func _on_star_timer_timeout() -> void:
	if stars_acquired > 0 && index <= len(stars) - 1:
		trigger_star(stars[index])
		flash_text(messages[index])
		stars_acquired -= 1
		index += 1
		
		star_timer.start()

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
	get_owner().fade_music(0.0)

func scene_transit() -> void:
	if transit_mode == "restart":
		get_tree().reload_current_scene()
	elif transit_mode == "menu":
		get_tree().change_scene_to_file("res://scenes/MainMenuScene.tscn")

func _on_transit_timer_timeout() -> void:
	scene_transit()
