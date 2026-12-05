extends Resource
class_name itemRes

@export var chance: float
@export var texture: Texture
@export var effect: Texture
@export var description: String 
@export var name: String
@export var id: String

func _init(def_chance = 0.0, def_texture = null, def_effect = null, def_description = "", def_name = "", def_id = "0"):
	chance = def_chance
	texture = def_texture
	description = def_description
	name = def_name
	id = def_id
	effect = def_effect
