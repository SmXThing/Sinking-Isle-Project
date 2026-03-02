extends Node2D

@onready var eta: AnimatedSprite2D = $Title/Eta
@onready var animator: AnimationPlayer = $SceneAnimations
@onready var animator_2: AnimationPlayer = $SecondaryAnimation
@onready var text: RichTextLabel = $Text
@onready var timer: Timer = $IntroTimer
@onready var sfx: AudioStreamPlayer2D = $SeaSfx

var music_index: int
var sfx_index: int

func _ready() -> void:
	globals.load_game_data()
	
	music_index = AudioServer.get_bus_index("Music")
	sfx_index = AudioServer.get_bus_index("SFX")
	
	AudioServer.set_bus_volume_db(music_index, linear_to_db(globals.music_volume))
	AudioServer.set_bus_volume_db(sfx_index, linear_to_db(globals.sound_volume))
	
	sfx.play()
	text.hide()
	timer.start()
	
	animator.play("hover")
	animator_2.play("fade_in")
	
	eta.play("clinging")

	set_process(false)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ENTER"):
		$Splash.play()
		text.hide()
		animator_2.stop()
		animator.play("drop")
		set_process(false)

func _on_intro_timer_timeout() -> void:
	text.show()
	set_process(true)

func scene_transit() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenuScene.tscn")
