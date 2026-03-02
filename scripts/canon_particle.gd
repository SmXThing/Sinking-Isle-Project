extends CPUParticles2D

func _ready() -> void:
	$KillTimer.start()

func _on_kill_timer_timeout() -> void:
	queue_free()
