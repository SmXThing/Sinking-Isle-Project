extends Node2D

@onready var sounds: Node2D = $Sounds
@onready var theme: AudioStreamPlayer = $Sounds/Theme
@onready var water: TileMapLayer = $TileMaps/Water
@onready var detection_ray: RayCast2D = $TileMaps/Water/LimitDetection
@onready var flood_timer: Timer = $FloodTimer
@onready var player: CharacterBody2D = $Eta
@onready var hud: CanvasLayer
@onready var cover: ColorRect = $Foreground/Cover

@onready var pause: Control = $UI/Pause
@onready var LC_HUD: Control = $UI/LevelComplete

@export var level_num: int
@export var water_speed: float = 60.0
@export var flood_time: float = 1.0

## Time Limit for Star. In order goes minutes, seconds
@export var time_limit: Array = [0, 0]

var flood_active: bool = false
var limit_reached: bool = false

var actual_time_limit: float
var run_time: float = 0
var time_formated: String

func _ready() -> void:
	set_process(false)
	LC_HUD.hide()
	
	hud = player.get_HUD()
	hud.set_time(format_time(run_time))
	
	actual_time_limit = (time_limit[0] * 60 + time_limit[1])
	LC_HUD.time_limit = format_time(actual_time_limit) + "00"
	
	flood_timer.wait_time = flood_time
	
	if get_node_or_null("/root/Level/Eta"):
		player = get_node_or_null("/root/Level/Eta")
	
	var tween = create_tween()
	tween.tween_property(cover, "color", Color(0, 0, 0, 0), 2.5)
	
	$StartTimer.start()

func _process(delta: float) -> void:
	run_time += delta
	hud.set_time(format_time(run_time))
	
	water.global_position.y -= water_speed * delta * int(flood_active)
	
	if detection_ray != null && detection_ray.is_colliding():
		if detection_ray.get_collider().is_in_group("WaterLimit"):
			detection_ray.queue_free()
			limit_reached = true
	
	if limit_reached && water_speed > 0:
		water_speed -= water_speed/40

func _on_flood_timer_timeout() -> void:
	flood_active = true

func trigger_cutscene() -> void:
	player.enter_cutscene()

func end_cutscene() -> void:
	player.exit_cutscene()

func format_time(time: float) -> String:
	var milliseconds_remaining: int = round(time * 1000)
	
	@warning_ignore("integer_division")
	var minutes: int = milliseconds_remaining/60000 
	milliseconds_remaining = milliseconds_remaining%60000
	var seconds = milliseconds_remaining/1000.0
	
	return (str(minutes) + ":" + (str(seconds) if seconds > 9.999 else "0" + str(seconds)))

func check_stars() -> void:
	player.enter_cutscene()
	cover.show()
	
	if pause:
		pause.queue_free()
	LC_HUD.show()
	
	var cover_tween = create_tween()
	fade_music(0.35)
	
	cover_tween.tween_property(cover, "color", Color(0, 0, 0, 0.6), 1.0)
	set_process(false)
	
	if run_time < actual_time_limit:
		LC_HUD.trigger_flag("time")
	if !player.took_damage():
		LC_HUD.trigger_flag("no_hit")
	if len($Enemies.get_children()) == 0:
		LC_HUD.trigger_flag("enemies")
	
	LC_HUD.trigger_end()

func start_sequence() -> void:
	set_process(true)
	
	flood_timer.start()
	if theme != null:
		theme.play()

func _on_start_timer_timeout() -> void:
	player.can_start = true

func fade_music(volume: float) -> void:
	var vol_tween = create_tween()
	for sound in sounds.get_children():
		if sound is AudioStreamPlayer:
			vol_tween.tween_property(sound, "volume_linear", volume, 1.0)

func can_pause() -> bool:
	return player.alive
