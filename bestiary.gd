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
		return   # to było zamknięcie, nic nie odświeżamy
	_refresh_list()

func _refresh_list() -> void:
	print("odświeżam listę")
