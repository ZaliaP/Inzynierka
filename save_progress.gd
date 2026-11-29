extends Node


const save_location_fish = "user://FishData.json"
const save_location_items = "user://ItemsData.json"

var fish: Dictionary = { }
var items: Array = []

func _ready() -> void:
	_load_fish()
	_load_items()
	
func _save():
	var file = FileAccess.open(save_location_fish, FileAccess.WRITE)
	file.store_string(JSON.stringify(fish, "\t"))
	file.close()

func _save_item():
	var file = FileAccess.open(save_location_items, FileAccess.WRITE)
	file.store_string(JSON.stringify(items, "\t"))
	file.close()

func _load_fish():
	if FileAccess.file_exists(save_location_fish):
		var file = FileAccess.open(save_location_fish, FileAccess.READ)
		var data = JSON.parse_string(file.get_as_text())
		file.close()
		if data is Dictionary:
			fish = data
		
		var save_data = data.duplicate()
		fish = save_data
		
func _load_items():
	if FileAccess.file_exists(save_location_items):
		var file = FileAccess.open(save_location_items, FileAccess.READ)
		var data = JSON.parse_string(file.get_as_text())
		file.close()
		if data is Array:
			items = data
		
		
func _add_fish(fish_name: String) -> void:
	fish[fish_name] = fish.get(fish_name, 0) + 1
	_save()
	
func _add_item(item_id: String) -> void:
	items.append(item_id) 
	_save_item()
	
func _all_fish() -> int:
	var total := 0
	for count in fish.values():
		total += int(count)
	return total
	
