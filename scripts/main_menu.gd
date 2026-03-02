extends Control

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func _on_options_pressed() -> void:
	$Click.play()
	if get_owner():
		get_owner().summon_options()

func _on_exit_game_pressed() -> void:
	$Click.play()
	if get_owner():
		get_owner().cover_scene("quit")

func _on_start_game_pressed() -> void:
	$Click.play()
	if get_owner():
		get_owner().summon_levels()
