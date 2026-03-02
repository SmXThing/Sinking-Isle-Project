extends CharacterBody2D

@export var fire_rate: float = 2.0
@export var projectile_scene: PackedScene
@export var rotation_speed: float = 5.0  # radians per second
#@export var detection_radius: float = 300.0  # only track player within this range

@onready var shoot_timer = $ShootCooldown
@onready var buffer_timer = $Buffer
@onready var muzzle = $Sprite/SpawnMarker  # should be offset from center so it rotates with the enemy
@onready var canon = $Sprite

@export var quadrant: int # For starting rotation

const const_rotation = PI - atan2(2, 1) # Measured exactly as the rotation of the cannon sprite
var default_rotation: float

var target: CharacterBody2D
var tracking: bool = false
var can_shoot: bool = false

var player: Node2D = null

var direction_x = 0

var projectile: PackedScene = preload("res://scenes/Shooter_P.tscn")
var particles: PackedScene = preload("res://scenes/canon_particle.tscn")

var dead: bool = false

func _ready():
	default_rotation = const_rotation - (PI/4 + ((PI/2) * (quadrant - 1)))
	$Sprite.global_rotation = default_rotation
	canon.play("idle")

func _physics_process(delta):
	if !dead:
		if target != null && tracking:
			$RayCastTracker.target_position = target.global_position - global_position
			if !$RayCastTracker.is_colliding():
				can_shoot = true
				var target_angle = const_rotation + (atan2($RayCastTracker.target_position.y, $RayCastTracker.target_position.x))
				$Sprite.global_rotation = lerp_angle($Sprite.global_rotation, target_angle, rotation_speed * delta)
				
				if canon.animation not in ["charge_up", "shoot"]:
					canon.play("charge_up")
				
				if shoot_timer.is_stopped():
					shoot_timer.start()
			else:
				shoot_timer.stop()
				$Sprite.global_rotation = lerp_angle($Sprite.global_rotation, default_rotation, rotation_speed * delta)
				can_shoot = false
				
				if canon.animation not in ["idle", "charge_down"]:
					canon.play("charge_down")
		else:
			shoot_timer.stop()
			$Sprite.global_rotation = lerp_angle($Sprite.global_rotation, default_rotation, rotation_speed * delta)
			can_shoot = false
			
			if canon.animation not in ["idle", "charge_down"]:
				canon.play("charge_down")
	else:
		shoot_timer.stop()

func kill():
	var instance = particles.instantiate()
	instance.global_position = global_position
	instance.emitting = true
	get_owner().add_child(instance)
	
	dead = true
	$Sprite/HitboxArea.queue_free()
	$CanonBreak.play()
	canon.play("crash")
	$KillTimer.start()

func shoot():
	if can_shoot && target != null:
		$Shoot.play()
		canon.play("shoot")
		
		shoot_timer.start()
		var distance = target.global_position - global_position
		
		var instance = projectile.instantiate()
		instance.global_position = muzzle.global_position
		instance.direction = distance.normalized()
		instance.z_index = z_index - 1
		get_owner().add_child(instance)

func _on_detection_area_entered(area: Area2D) -> void:
	if area.is_in_group("Player"):
		tracking = true
		if area.get_owner() is CharacterBody2D:
			target = area.get_owner()


func _on_detection_area_exited(area: Area2D) -> void:
	if area.is_in_group("Player"):
		tracking = false
		target = null

func _on_shoot_cooldown_timeout() -> void:
	shoot()
	$ShootCooldown.start()

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("PlayerProjectile"):
		kill()

func _on_sprite_animation_finished() -> void:
	if canon.animation == "shoot":
		canon.play("idle")


func _on_kill_timer_timeout() -> void:
	queue_free()
