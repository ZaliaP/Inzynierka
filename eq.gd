extends CanvasLayer

@onready var button_exit_eq: Button = $ExitButton

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed) 
	button_exit_eq.pressed.connect(_close)
	_refresh_eq()

func _open() -> void:
	visible = true
	
func _close() -> void:
	visible = false


func _on_visibility_changed() -> void:
	if not visible:
		return 
	_refresh_eq()

func _refresh_eq() -> void:
	for i in range(FishData.items.size()):
		var proper_item = $ItemContainer.get_children()
		var pro_item = proper_item[i]    
		
		if SaveProgress.items.has(FishData.items[i].id):
			var item : itemRes = FishData._find_item_from_id(FishData.items[i].id)
			if item == null:
				return
			pro_item.get_node("ItemTexture").texture = item.texture
			pro_item.get_node("ItemTexture").stretch_mode = 0
			#bluegill_texture.modulate.v = 1
			#bluegill_name_label.text = FishData.fish_name[i]
			pro_item.get_node("Name").text = item.name
			
			pro_item.get_node("Description").text = item.description
			#bluegill_caught_count.text = count
	
