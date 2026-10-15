extends Node


const save_location = "user://SaveFile.json"

var fish: Dictionary = { }

func _ready() -> void:
	_load()
	
func _save():
	var file = FileAccess.open(save_location, FileAccess.WRITE)
	file.store_string(JSON.stringify(fish, "\t"))
	file.close()

func _load():
	if FileAccess.file_exists(save_location):
		var file = FileAccess.open(save_location, FileAccess.READ)
		var data = JSON.parse_string(file.get_as_text())
		file.close()
		if data is Dictionary:
			fish = data

#func _save():
#	var file = FileAccess.open(save_location, FileAccess.WRITE)
#	file.store_var(fish.duplicate())
#	file.close()
	
#func _load():
#	if FileAccess.file_exists(save_location):
#		var file = FileAccess.open(save_location, FileAccess.READ)
#		var data = file.get_var()
#		file.close()
		
		var save_data = data.duplicate()
		fish = save_data
		
func _add_fish(fish_name: String) -> void:
	fish[fish_name] = fish.get(fish_name, 0) + 1
	_save()
	
func _all_fish() -> int:
	var total := 0
	for count in fish.values():
		total += int(count)
	return total
	

#cele testowe
func _reset_fish() -> void:
	fish = {}
	_save()
	
