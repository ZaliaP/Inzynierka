extends Node

const HOOK_START_Y: float = 223.0
const HOOK_WATER_Y: float = 490.0
const NO_BITE_CHANCE: float = 0.2

var catch_count: int =0 #ile ryb
var indicator_speed: float = 300 #prędkość
var indicator_direction: int = 1 #strona
var bob_tween: Tween = null #jaka ryba
var current_fish: String = " " #nazwa ryby
var current_fish_index: int = 0 
var current_fish_weight: float = 0

#jakie ryby możemy łowić
var fish_name: Array[String] = [
	"Sardynki", "Bass", "Sum", "Trout", "Pike", "Legendary Carp"
]

var caught_count: Array[int] = [8, 0, 0, 0, 0, 0]

var fish_weights: Array[int] = [60, 20, 10, 7, 2, 1] #szansa na złowienie danej ryby, w procentach
var fish_zone_widths: Array[int] = [130, 100, 80, 65, 50, 35] #rozmiar paska łowienia
var fish_min_weights: Array[float] = [0.2, 1.5, 2.0, 0.5, 5.0, 15.0]
var fish_max_weights: Array[float] = [0.8, 5.0, 8.0, 2.5, 15.0, 40.0]

var fishing_time_min: Array[float] = []
var fishing_time_max: Array[float] = []
