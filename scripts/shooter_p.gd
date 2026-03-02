extends CharacterBody2D

@export var speed: float = 200.0
@export var damage: int = 10
var direction: Vector2  # set this after instantiating
var direction_x: float

func _ready() -> void:
	$Sprites.play("default")
	direction_x = round(direction.x)
	velocity = direction * speed

func _physics_process(_delta: float) -> void:
	move_and_slide()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("SolidTile"):
		crash()

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Player"):
		crash()

func crash() -> void:
	if $HitboxArea:
		velocity = Vector2(0, 0)
		$HitboxArea.queue_free()
		$Sprites.play("crash")
		$Canonball.play()
		$KillTimer.start()

func _on_kill_timer_timeout() -> void:
	queue_free()
