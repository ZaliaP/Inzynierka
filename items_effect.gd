extends CanvasLayer

func _ready() -> void:
	_refresh_effects()
	
func _refresh_effects() -> void:
	for i in range(FishData.items.size()):
		if SaveProgress.items.has(FishData.items[i].id):
			var item : itemRes = FishData._find_item_from_id(FishData.items[i].id)
			if item == null:
				return
			$"../ItemsEffect".get_child(i).texture = item.effect
