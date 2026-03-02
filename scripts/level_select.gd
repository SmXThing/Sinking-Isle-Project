extends Control

@onready var level_0: TextureButton = $HContainer/Tutorial
@onready var level_1: TextureButton = $HContainer/Verdant
@onready var level_2: TextureButton = $HContainer/Undergrowth
@onready var level_3: TextureButton = $HContainer/Grotto

@onready var lvl2_lock: Sprite2D = $Lvl2Lock
@onready var lvl3_lock: Sprite2D = $Lvl3Lock

@onready var l1_star_1: Sprite2D = $HContainer/Tutorial/Stars/LStar
@onready var l1_star_2: Sprite2D = $HContainer/Tutorial/Stars/MStar
@onready var l1_star_3: Sprite2D = $HContainer/Tutorial/Stars/RStar

@onready var l2_star_1: Sprite2D = $HContainer/Verdant/Stars/LStar
@onready var l2_star_2: Sprite2D = $HContainer/Verdant/Stars/MStar
@onready var l2_star_3: Sprite2D = $HContainer/Verdant/Stars/RStar

var lvl_1_stars: Array
var lvl_2_stars: Array

var unlock_level_cheat_flag: bool
var level_2_flag: bool
var level_3_flag: bool

func _ready() -> void:
	lvl_1_stars = [l1_star_1, l1_star_2, l1_star_3]
	lvl_2_stars = [l2_star_1, l2_star_2, l2_star_3]
	
	for star in lvl_1_stars:
		star.hide()
	
	for star in lvl_2_stars:
		star.hide()
	
	level_2.disabled = true
	lvl2_lock.show()
	level_2.modulate = Color(0.416, 0.416, 0.416, 1)
	
	level_3.disabled = true
	lvl3_lock.show()
	level_3.modulate = Color(0.416, 0.416, 0.416, 1)
	
	update()

func _process(_delta: float) -> void:
	pass

func update() -> void:
	if globals.level_1_stars > 0:
		for num in range(0, globals.level_1_stars):
			lvl_1_stars[num].show()
	
	if globals.level_2_stars > 0:
		for num in range(0, globals.level_2_stars):
			lvl_2_stars[num].show()

func _on_tutorial_pressed() -> void:
	$Click.play()
	if get_owner():
		get_owner().cover_scene("Tutorial")

func _on_tutorial_mouse_entered() -> void:
	shift_button(level_0, 24)

func _on_tutorial_mouse_exited() -> void:
	shift_button(level_0, 32)

func _on_verdant_pressed() -> void:
	$Click.play()
	if get_owner():
		get_owner().cover_scene("VerdantGrove")

func _on_verdant_mouse_entered() -> void:
	shift_button(level_1, 24)

func _on_verdant_mouse_exited() -> void:
	shift_button(level_1, 32)

func _on_undergrowth_pressed() -> void:
	$Click.play()
	if get_owner():
		get_owner().cover_scene("Undergrowth")

func _on_undergrowth_mouse_entered() -> void:
	if !level_2.disabled:
		shift_button(level_2, 24)

func _on_undergrowth_mouse_exited() -> void:
	if !level_2.disabled:
		shift_button(level_2, 32)

func _on_grotto_pressed() -> void:
	$Click.play()
	if get_owner():
		get_owner().cover_scene("FloodedGrotto")

func _on_grotto_mouse_entered() -> void:
	if !level_2.disabled:
		shift_button(level_3, 24)

func _on_grotto_mouse_exited() -> void:
	if !level_2.disabled:
		shift_button(level_3, 32)

func shift_button(button: TextureButton, pos_y: float) -> void:
	var tween = create_tween()
	tween.tween_property(button, "global_position:y", pos_y, 0.2).set_trans(Tween.TRANS_SINE)

func _on_x_pressed() -> void:
	$Click.play()
	if get_owner():
		get_owner().reset()
