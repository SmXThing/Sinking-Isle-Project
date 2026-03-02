extends Node

var music_volume: float = 0.50
var sound_volume: float = 0.75
var level_1_stars: int = 0
var level_2_stars: int = 0
var invincibility: bool = false

var save_file: Array

'''
	Save File Rows:
		0 - Music Volume
		1 - Sound Volume
		2 - Level Unlock Cheat
		3 - Level 2 Unlocked
		4 - Level 3 Unlocked
	
	Note: Save file collumn '0' is the name of the value. Safe file collumn '1' is the value as a string
'''

func save_game() -> void:
	var save: FileAccess = FileAccess.open("user://save_data.csv", FileAccess.WRITE)

	if save:
		var save_csv: Array = [
			PackedStringArray(["music_volume",str(music_volume)]),
			PackedStringArray(["sound_volume",str(sound_volume)]),
			PackedStringArray(["level_1_stars",str(level_1_stars)]),
			PackedStringArray(["level_2_stars",str(level_2_stars)]),
			PackedStringArray(["invincibility",str(invincibility)])
		]

		for line in save_csv:
			if line is PackedStringArray:
				save.store_csv_line(line)

		save.close()

func load_game_data() -> void:
	save_file = []
	
	var save: FileAccess = FileAccess.open("user://save_data.csv", FileAccess.READ)
	
	if save:
		var line: int = 0
		
		while !save.eof_reached():
			save_file.append(save.get_csv_line())
			
			if line == 0:
				music_volume = float(save_file[line][1])
			elif line == 1:
				sound_volume = float(save_file[line][1])
			elif line == 2:
				level_1_stars = int(save_file[line][1])
			elif line == 3:
				level_2_stars = int(save_file[line][1])
			elif line == 4:
				invincibility = save_file[line][1] == "true"
			
			line += 1
		
		save.close()

# For Debugging
func reset_game_data() -> void:
	music_volume = 75.0
	sound_volume = 75.0
	level_1_stars = 0
	level_2_stars = 0
	invincibility = false
	save_game()
