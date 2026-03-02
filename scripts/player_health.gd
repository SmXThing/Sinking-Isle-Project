extends CanvasLayer

@export var player: CharacterBody2D
@export var dash_timer: Timer

@onready var hp_bar: TextureProgressBar = $Elements/HP
@onready var air_bar: TextureProgressBar = $Elements/AIR
@onready var dash_bar: TextureProgressBar = $Elements/SPRINT
@onready var time_label: Label = $Elements/TimeElapsed
@onready var instruction: Label = $Elements/Instruction

@onready var GO_HUD: Node2D = $GameOverLayer/GameOver

const max_hp: int = 8
const max_air: int = 100
const max_dash: float = 100

var dash_active: bool = false
var flashing: bool = false

func _ready() -> void:
	hp_bar.value = max_hp
	air_bar.value = max_air
	dash_bar.value = max_dash

func _process(_delta: float) -> void:
	if dash_active:
		dash_bar.value = round((dash_timer.wait_time - dash_timer.time_left) * 100 /dash_timer.wait_time)

func reset_dash() -> void:
	dash_bar.value = max_dash

func set_time(time: String) -> void:
	time_label.text = time

func _on_flash_timer_timeout() -> void:
	if instruction.visible:
		instruction.hide()
	else:
		instruction.show()
	$FlashTimer.start()

func is_flashing() -> bool:
	return flashing

func flash(start: bool) -> void:
	if start:
		flashing = true
		$FlashTimer.start()
	else:
		flashing = false
		$FlashTimer.stop()
		instruction.hide()

func game_over():
	GO_HUD.trigger()
