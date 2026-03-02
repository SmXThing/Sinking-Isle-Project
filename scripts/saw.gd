extends TileMapLayer
##Toggles saw movement. When on, saws will move according to their speed and move distance. Otherwise, saws will stay stationary.
@export var toggle_movement: bool = true
@export var move_distance: float = 50.0
@export var speed: float = 2.0
@export var damage: int = 10
##Determines which way the saw will start traveling initially (It is best to keep value at 0 or 1)
@export var direction: Vector2 = Vector2(1, 0)

var start_pos: Vector2

func _ready():
	start_pos = global_position

func _physics_process(_delta: float):
	if toggle_movement:
		global_position = start_pos + sin(Time.get_ticks_msec() * 0.001 * speed) * move_distance * direction
