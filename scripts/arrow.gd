extends CharacterBody2D

const speed = 480.0

var spawn_pos: Vector2
var direction: float

var tile_particles: PackedScene = preload("res://scenes/TileParticles.tscn")

func _ready() -> void:
	global_position = spawn_pos
	velocity.x = direction * speed
	scale.x = direction
	$Sounds/Shoot.play()

func _physics_process(_delta: float) -> void:
	move_and_slide()

func check_breakable_tiles() -> void:
	for tilemap in get_tree().get_nodes_in_group("BreakableTile"):
		if not tilemap is TileMapLayer:
			continue

		var tm: TileMapLayer = tilemap as TileMapLayer
		var cell: Vector2i = tm.local_to_map(tm.to_local(global_position)) + Vector2i(int(direction), 0)
		
		if tm.get_cell_source_id(cell) != -1:
			break_adjacent_tiles(tm, cell)
			$Sounds/TileBreak.play()
			crash()

func break_adjacent_tiles(tm: TileMapLayer, cell: Vector2i) -> void:
	for num_x in range(-1, 2):
		for num_y in range(-1, 2):
			var new_cell: Vector2i = cell + Vector2i(num_x, num_y)
			
			if tm.get_cell_source_id(new_cell) != -1:
				var data: TileData = tm.get_cell_tile_data(new_cell)
				
				if data && data.get_custom_data("breakable"):
					spawn_tile_particles(tm, new_cell)
					tm.erase_cell(new_cell)
					break_adjacent_tiles(tm, new_cell)

func spawn_tile_particles(tilemap: TileMapLayer, cell: Vector2i) -> void:
	var particles: CPUParticles2D = tile_particles.instantiate() as CPUParticles2D
	
	var tile_center_local: Vector2i = tilemap.map_to_local(cell)
	particles.global_position = tilemap.to_global(tile_center_local)
	
	get_tree().current_scene.add_child(particles)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)

func _on_hitbox_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("SolidTile"):
		crash()
	elif body.is_in_group("BreakableTile"):
		print()
		check_breakable_tiles()

func _on_hitbox_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"):
		crash()

func crash() -> void:
	$Sounds/BowHit.play()
	$HitboxArea.queue_free()
	$ArrowSprite.modulate = Color(1, 1, 1, 0)
	velocity.x = 0
	$WoodParticles.emitting = true
	$MetalParticles.emitting = true
	$KillTimer.start()

func _on_kill_timer_timeout() -> void:
	queue_free()
