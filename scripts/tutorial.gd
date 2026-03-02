extends CanvasLayer

@export var theme: AudioStreamPlayer
@export var flood_theme: AudioStreamPlayer
@export var water: TileMapLayer

@onready var instructions: Label = $Instruction
@onready var cover: ColorRect = $Cover
@onready var timer: Timer = $TriggerTimer

var trigger: int = 1

func _ready() -> void:
	timer.start()

func _process(_delta: float) -> void:
	if trigger == 1:
		if Input.is_action_pressed("KEY_W") || Input.is_action_pressed("KEY_A") || Input.is_action_pressed("KEY_S") || Input.is_action_pressed("KEY_D"):
			if timer.is_stopped():
				trigger = 2
				timer.start()
	elif trigger == 3:
		if Input.is_action_pressed("ENTER"):
			if timer.is_stopped():
				timer.start()
	elif trigger == 4:
		if Input.is_action_pressed("SHIFT"):
			show_text("", false)
	elif trigger == 5:
		if Input.is_action_pressed("ENTER"):
			if timer.is_stopped():
				timer.start()
	elif trigger == 6:
		if Input.is_action_just_pressed("SPACE"):
			if timer.is_stopped():
				theme.queue_free()
				
				if get_owner():
					get_owner().end_cutscene()
				
				timer.start()
				flood_theme.play(142.46)
				var vol_tween = create_tween()
				vol_tween.tween_property(flood_theme, "volume_linear", 0.5, 1.0)
				trigger = 0
				show_text("", false)

func _on_trigger_detection_area_entered(area: Area2D) -> void:
	if area.is_in_group("Trigger"):
		if area.name == "BreakTiles":
			timer.stop()
			show_text("SOME TILES CAN BE BROKEN WITH YOUR WEAPON\n\nPRESS 'ENTER' TO SHOOT", true)
			trigger = 3
		elif area.name == "Dash":
			timer.stop()
			show_text("SOMETIMES TO AVOID OBSTACLES OR REACH PLATFORMS, YOU WILL NEED TO DASH\n\nTHE COOLDOWN METER CAN BE SEEN BELOW THE AIR METER AT THE VERY BOTTOM\n\nPRESS 'LEFT SHIFT' TO DASH", true)
			trigger = 4
		elif area.name == "Enemies":
			timer.stop()
			show_text("ENEMIES CAN APPEAR.\n\nKILL THEM BY SHOOTING YOUR WEAPON\n\nIF YOUR HP REACHES 0, IT'S GAME OVER", true)
			trigger = 5
		elif area.name == "Flood":
			if get_owner():
				get_owner().trigger_cutscene()
			
			timer.stop()
			show_text("WATCH OUT FOR THE FLOOD!\n\nTHE WATER WILL NOW BEGIN TO RISE. YOU MUST REACH THE TOP BEFORE DROWNING!\n\nIF YOU RUN OUT OF AIR, IT'S GAME OVER!\n\nPRESS 'SPACE' TO BEGIN", true)
			trigger = 6
			var vol_tween = create_tween()
			vol_tween.tween_property(theme, "volume_linear", 0, 1.0)
			var water_tween = create_tween()
			water_tween.tween_property(water, "global_position:y", $Watermarker.global_position.y, 5).set_trans(Tween.TRANS_SINE)
			
		area.queue_free()
func _on_trigger_timer_timeout() -> void:
	match trigger:
		0:
			get_owner().water_speed = 55
			return
		1:
			show_text("YOU CAN USE [WASD] TO MOVE\n\nPRESS 'SPACE' WHILE ON WALLS TO WALLJUMP", true)
			return
		_:
			show_text("", false)

func show_text(text: String, showing: bool) -> void:
	var cover_tween = create_tween()
	var text_tween = create_tween()
	
	if showing:
		cover.color = Color(0, 0, 0, 0)
		instructions.modulate = Color(1, 1, 1, 0)
		
		instructions.text = text
		
		cover_tween.tween_property(cover, "color", Color(0, 0, 0, 0.7), 1.0)
		text_tween.tween_property(instructions, "modulate", Color(1, 1, 1, 1), 1.0)
	else:
		cover_tween.tween_property(cover, "color", Color(0, 0, 0, 0), 1.0)
		text_tween.tween_property(instructions, "modulate", Color(1, 1, 1, 0), 1.0)
