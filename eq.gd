extends CanvasLayer

@onready var button_exit_eq: Button = $ExitButton

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed) 
	button_exit_eq.pressed.connect(_close)

func _open() -> void:
	visible = true
	
func _close() -> void:
	visible = false


func _on_visibility_changed() -> void:
	if not visible:
		return 
	#_refresh_bestiary()

#func _refresh_bestiary() -> void:
	
