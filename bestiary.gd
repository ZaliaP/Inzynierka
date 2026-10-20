extends CanvasLayer
@onready var button_exit_bestiray: Button = $ExitButton

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed) #uważać na to, żeby dobrą funckję podpiąć do stygnału, bo to SYGNAŁ
	button_exit_bestiray.pressed.connect(_close)

func _open() -> void:
	visible = true
	print(visible)
	
func _close() -> void:
	visible = false
	print(visible)


func _on_visibility_changed() -> void:
	if not visible:
		return 
	_refresh_bestiary()

func _refresh_bestiary() -> void:
	for i in range(FishData.fish_name.size()):
		var proper_fish = $Scroll/BestiaryContainer.get_children()
		var pro_fish = proper_fish[i]    
		
		if SaveProgress.fish.get(FishData.fish_name[i], 0) > 0:
			pro_fish.get_node("FishTexture").modulate.v = 1
			#bluegill_texture.modulate.v = 1
			#bluegill_name_label.text = FishData.fish_name[i]
			pro_fish.get_node("NameLabel/FishNameLabel").text = FishData.fish_name[i]
			
			var count = str(int(SaveProgress.fish.get(FishData.fish_name[i], 0))) 
			pro_fish.get_node("CaughtLabel/FishCaughtLabel").text = count
			#bluegill_caught_count.text = count
			
	
