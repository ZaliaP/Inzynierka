extends Node

const HOOK_START_Y: float = 223.0
const HOOK_WATER_Y: float = 490.0
const HOOK_START_X: float = 580.0
var HOOK_WATER_X: float = 0.0
const NO_BITE_CHANCE: float = 0.15

var catch_count: int =0 #ile ryb
var indicator_speed: float = 300 #prędkość
var indicator_direction: int = 1 #strona
var bob_tween: Tween = null #jaka ryba
var current_fish: String = " " #nazwa ryby
var current_fish_index: int = 0 
var current_fish_weight: float = 0
var current_fish_time: float = 0
var current_fish_rep: int = 0
var current_fish_drawing: int = 0

#jakie ryby możemy łowić
var fish_name: Array[String] = [
	"Sardynki", "Bielona", "Sum", "Karp", "Krewetka", "Rekin Z."
]

var caught_count: Array[int] = [0, 0, 0, 0, 0, 0]

var fish_drawing = [
	preload("res://art/sardynki.png"),
	preload("res://art/bielona.png"),
	preload("res://art/sum.png"),
	preload("res://art/carp.png"),
	preload("res://art/krewetka.png"),
	preload("res://art/rekin.png")
]

var fish_weights: Array[int] = [50, 20, 10, 8, 7, 5] #szansa na złowienie danej ryby, w procentach
var fish_zone_widths: Array[int] = [130, 100, 80, 65, 50, 35] #rozmiar paska łowienia
var fish_min_weights: Array[float] = [0.2, 1.5, 2.0, 0.5, 5.0, 15.0]
var fish_max_weights: Array[float] = [0.8, 5.0, 8.0, 2.5, 15.0, 40.0]

var fishing_time_min: Array[float] = [1.5, 1.3, 1.0, 0.7, 0.5, 0.35]
var fishing_time_max: Array[float] = [2.0, 1.5, 1.2, 1.0, 0.8, 0.5]
var fish_rep_min: Array[int] = [1, 1, 1, 1, 1, 1]
var fish_rep_max: Array[int] = [3, 3, 2, 2, 2, 1]

#przedmioty do ekwipunku
var current_item: String = " " #nazwa ryby
var current_item_id: String = "0" 
var current_item_texture: Texture = null

var items : Array[itemRes] = [
	preload("res://items/seed.tres"),
	preload("res://items/worm.tres")
	]

var pull_items : Array[itemRes] = [
	preload("res://items/seed.tres"),
	preload("res://items/worm.tres")
]
	
func _find_item_from_id (item_id : String) -> itemRes:
	for i in range(items.size()):
		if items[i].id == item_id:
			return items[i]
	return

func _new_item_pull() -> void:
	for i in range(items.size()):
		if SaveProgress.items.has(items[i].id):
			pull_items.erase(items[i])
	
	print(pull_items)
