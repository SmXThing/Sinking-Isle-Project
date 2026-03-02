extends Control

var music_index: int
var sfx_index: int

var triggered: bool

func _ready() -> void:
	set_process(false)
	music_index = AudioServer.get_bus_index("Music")
	sfx_index = AudioServer.get_bus_index("SFX")
	
	$Invincibility.button_pressed = globals.invincibility
	$MusicVolume.value = globals.music_volume
	$SoundVolume.value = globals.sound_volume

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ESC"):
		exit()

func pop_up() -> void:
	set_process(true)
	triggered = true

func exit() -> void:
	set_process(false)
	triggered = false
	if get_owner():
		get_owner().reset()

func is_triggered() -> bool:
	return triggered

func _on_music_volume_changed(value: float) -> void:
	globals.music_volume = $MusicVolume.value
	AudioServer.set_bus_volume_db(music_index, linear_to_db(globals.music_volume))

func _on_sound_volume_changed(value: float) -> void:
	globals.sound_volume = $SoundVolume.value
	AudioServer.set_bus_volume_db(sfx_index, linear_to_db(globals.sound_volume))

func _on_exit_pressed() -> void:
	$Click.play()
	globals.save_game()
	exit()
	
func _on_level_unlock_toggled(toggled_on: bool) -> void:
	globals.invincibility = toggled_on
