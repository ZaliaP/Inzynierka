extends Node2D

#stany gry
enum State {IDLE, CASTING, WAITING, BITTING, REELING, SUCCESS, FAIL}
var current_state: State = State.IDLE


@onready var status_label: Label = $UI/StatusLabel
@onready var catch_label: Label = $UI/CatchLabel
@onready var fish_label: Label = $UI/FishLabel
@onready var fishing_line: Line2D = $Gamelayer/FishingLine
@onready var hook: ColorRect = $Gamelayer/Hook
@onready var catch_bar: Control = $Gamelayer/CatchBar
@onready var indicator: ColorRect = $Gamelayer/CatchBar/Indicator
@onready var target_zone: ColorRect = $Gamelayer/CatchBar/TargetZone
@onready var bite_timer: Timer = $BiteTimer
@onready var hook_timer: Timer = $HookTimer
@onready var quick_time_event: TextureProgressBar = $Gamelayer/CatchBar/Qte
@onready var fish_texture: TextureRect = $UI/FishTexture
@onready var button_bestiray: Button = $UI/OpenBestiary
@onready var button_eq: Button = $UI/OpenEQ
@onready var bestiary: CanvasLayer = $Bestiary
@onready var eq: CanvasLayer = $EQ

#@export var update_effect: CanvasLayer
var tween_qte: Tween
var animation_bob: Tween
var _active = false
var rep
var item_chance: float = 0.5
var co_wypadlo: int
var total_item: float = 0

const FISH_NUMBER: int = 10

func _update_catch_label() -> void:
	catch_label.text = "%d" % SaveProgress._all_fish()
	
func _update_eq_button() -> void:
	if SaveProgress._all_fish() < FISH_NUMBER:
		button_eq.text = "%d/%d" % [SaveProgress._all_fish(), FISH_NUMBER]
	else:
		button_eq.text = "Plecak"

#logika gry
func _ready() -> void:
	button_bestiray.pressed.connect(_open_bestiary)
	button_eq.pressed.connect(_open_eq)
	
	catch_bar.visible = false
	hook.visible = false
	bite_timer.timeout.connect(_on_bite_timer_timeout)
	hook_timer.timeout.connect(_on_hook_timer_timeout)
	_set_state(State.IDLE)
	_update_catch_label()
	_update_eq_button()
	FishData._new_item_pull()
	
func _open_bestiary() -> void:
	bestiary._open()
	

func _open_eq() -> void:
	if SaveProgress._all_fish() >= FISH_NUMBER:
		eq._open()

func _process(delta: float) -> void:
	if hook.visible:
		#fishing_line.set_point_position(1, hook.position + Vector2(150.0, -100.0))
		fishing_line.set_point_position(2, hook.position + Vector2(5.0, 0.0))
	if current_state != State.REELING:
		return
	_move_indicator(delta)
	

func _move_indicator(delta: float) -> void:
	var max_x: float = catch_bar.size.x - indicator.size.x
	indicator.position.x += FishData.indicator_speed * FishData.indicator_direction * delta
	if indicator.position.x >= max_x:
		indicator.position.x = max_x
		FishData.indicator_direction = -1
	elif indicator.position.x <= 0.0:
		indicator.position.x = 0.0
		FishData.indicator_direction = 1


func _reset_indicator() -> void:
	var max_x: float = catch_bar.size.x - indicator.size.x
	indicator.position.x = randf_range(0.0, max_x)
	FishData.indicator_direction = 1 if randf() > 0.5 else -1


func _set_state(new_state: State) -> void:
	current_state = new_state
	match new_state: 
		State.IDLE:
			status_label.text = "Kliknij, aby zacząć łowić"
			fish_label.text = ""
			catch_bar.visible = false
		State.CASTING:
			status_label.text = " "
			FishData.HOOK_WATER_X = randf_range(250.0, 400.0)
		#State.CASTING:
			#status_label.text = "Waiting for a bite..."
		State.BITTING:
			if animation_bob:
				animation_bob.kill()
				animation_bob = null
			status_label.text = "Coś bierze, kliknij aby spróbować to złowić"
			_start_bob()
		State.REELING:
			status_label.text = "Kliknij, aby zatrzymać pasek przed dojściem do końca"
			catch_bar.visible = true
			target_zone.size.x = FishData.fish_zone_widths[FishData.current_fish_index]
			var zone_max_x: float = catch_bar.size.x - target_zone.size.x
			target_zone.position.x = randf_range(0.0, zone_max_x)
			_reset_indicator()
			_start_bob()
			hook_timer.wait_time = randf_range(3.0, 6.0)
			hook_timer.start()
		State.SUCCESS:
			catch_bar.visible = false
		State.FAIL:
			status_label.text = "Ryba uciekła"
			fish_label.text = " "
			catch_bar.visible = false
			
			
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("akcja"):
		match current_state:
			State.IDLE:
				_cast()
			State.BITTING:
				_set_hook()
			State.REELING:
				if event.is_action_pressed("akcja") and _active:
					_active = false
					_attempt_catch()


func _cast() -> void:
	_set_state(State.CASTING)
	hook.visible = true
	var tween: Tween = create_tween()
	#tween.tween_property(hook, "position:y", FishData.HOOK_WATER_Y, 0.8).set_ease(Tween.EASE_IN)
	tween.tween_property(hook, "position", Vector2(FishData.HOOK_WATER_X,FishData.HOOK_WATER_Y), 0.8).set_ease(Tween.EASE_IN)
	_animation_bob()
	tween.tween_callback(func() -> void:
		bite_timer.wait_time = randf_range(1.5, 3.5)
		bite_timer.start()
		_set_state(State.WAITING))
	
func _animation_bob() -> void:
	animation_bob = create_tween().set_loops()
	animation_bob.tween_property(hook, "position", Vector2(FishData.HOOK_WATER_X, FishData.HOOK_WATER_Y), 1.0) # Uses TRANS_LINEAR.
	animation_bob.set_trans(Tween.TRANS_SINE)
	animation_bob.tween_property(hook, "position", Vector2(FishData.HOOK_WATER_X, FishData.HOOK_WATER_Y-5), 1.0)

func _set_hook() -> void:
	hook_timer.stop()
	#losowanie czy przedmiot czy ryba
	if SaveProgress._all_fish() >= FISH_NUMBER:
		print(" ")
		print(total_item)
		for i in range(FishData.items.size()):
			total_item += FishData.items[i].chance
		var roll: int = randi_range(0, 100)
		print("Roll %d" % roll)
		print(total_item)
		if total_item > roll:
			FishData.current_fish_time = randf_range(4.0, 7.0)
			FishData.current_fish_rep = randi_range(1, 4)
			co_wypadlo = 2
			if !FishData.pull_items.is_empty():
				_pick_item()
			else:
				co_wypadlo = 1
				_pick_fish()
		else: 
			co_wypadlo = 1
			_pick_fish()
	else:
		co_wypadlo = 1
		_pick_fish()
	_set_state(State.REELING)
	
	rep = FishData.current_fish_rep
	_fishing_remaining_rep()
	
	
	
func _fishing_remaining_rep() -> void:
	tween_qte = create_tween()
	quick_time_event.value = 100.0
	_active = true
	tween_qte.tween_property(quick_time_event, "value", 0, FishData.current_fish_time)
	tween_qte.connect("finished", _fail)
		
	
func _on_bite_timer_timeout() -> void:
	if randf() < FishData.NO_BITE_CHANCE:
		_no_bite()
		return
	_set_state(State.BITTING)
	hook_timer.wait_time = randf_range(1.5, 2.5)
	hook_timer.start()
	
	
func _no_bite() -> void:
	status_label.text = "Ryby nie chcą brać..."
	if animation_bob:
		animation_bob.kill()
		animation_bob = null
	await get_tree().create_timer(1.0).timeout
	var reel_tween: Tween = create_tween()
	#reel_tween.tween_property(hook, "position:y", FishData.HOOK_START_Y, 0.6).set_ease(Tween.EASE_OUT)
	reel_tween.tween_property(hook, "position", Vector2(FishData.HOOK_START_X, FishData.HOOK_START_Y), 0.6).set_ease(Tween.EASE_OUT)
	await reel_tween.finished
	hook.visible = false
	_set_state(State.IDLE)
	
func _on_hook_timer_timeout() -> void:
	_fail()
	
	
func _start_bob() -> void:
	_stop_bob()
	FishData.bob_tween = create_tween().set_loops()
	FishData.bob_tween.tween_property(hook, "position", Vector2(FishData.HOOK_WATER_X, FishData.HOOK_WATER_Y), 0.4) # Uses TRANS_LINEAR.
	FishData.bob_tween.set_trans(Tween.TRANS_SINE)
	FishData.bob_tween.tween_property(hook, "position", Vector2(FishData.HOOK_WATER_X, FishData.HOOK_WATER_Y-8), 0.4)
	#FishData.bob_tween.tween_property(hook, "position:x", FishData.HOOK_WATER_X , 0.35).set_ease(Tween.EASE_IN_OUT)
	#FishData.bob_tween.tween_property(hook, "position:y", FishData.HOOK_WATER_Y - 12.0, 0.35).set_ease(Tween.EASE_IN_OUT)
	#FishData.bob_tween.tween_property(hook, "position:y", FishData.HOOK_WATER_Y, 0.35).set_ease(Tween.EASE_IN_OUT)
	#FishData.bob_tween.tween_property(hook, "position", Vector2(FishData.HOOK_WATER_Y, FishData.HOOK_WATER_X), 0.35).set_ease(Tween.EASE_IN_OUT)
	
		
func _stop_bob() -> void:
	if FishData.bob_tween:
		FishData.bob_tween.kill()
		FishData.bob_tween = null
	hook.position.y = FishData.HOOK_WATER_Y
	hook.position.x = FishData.HOOK_WATER_X
		
		
func _attempt_catch() -> void:
	hook_timer.stop()	
	_active = false
	tween_qte.kill()
	rep -= 1
	
	if rep == 0:
		_success()
	else:
		await get_tree().create_timer(0.2).timeout
		_fishing_remaining_rep()
		
func _success() -> void:
	if co_wypadlo == 1:
		var fish: String = FishData.current_fish
		_update_catch_label()
		_update_eq_button()
		status_label.text = " "
		#fish_label.text = "Reeling in..."
		FishData.indicator_speed = min(FishData.indicator_speed + 20.0, 600.0)
		_set_state(State.SUCCESS)
		_stop_bob()
		var reel_tween: Tween = create_tween()
		#reel_tween.tween_property(hook, "position:y", FishData.HOOK_START_Y, 0.6).set_ease(Tween.EASE_OUT)
		reel_tween.tween_property(hook, "position", Vector2(FishData.HOOK_START_X, FishData.HOOK_START_Y), 0.6).set_ease(Tween.EASE_OUT)
		await reel_tween.finished
		hook.visible = false
		#status_label.text = "You caught a %.1f lb %s" % [FishData.current_fish_weight, fish]
		fish_label.text = "To %s" % [fish]
		fish_texture.texture = FishData.fish_drawing[FishData.current_fish_drawing]
		
		var i = FishData.fish_name.find(FishData.current_fish, 0)
		FishData.caught_count[i] += 1
		if FishData.current_fish == "Sardynki" and SaveProgress._all_fish() >= FISH_NUMBER:
			total_item += 2
		
		SaveProgress._add_fish(fish)
		
		_update_catch_label()
		_update_eq_button()
		await get_tree().create_timer(1.0).timeout
		fish_texture.texture = null
		_set_state(State.IDLE)
	else:
		var item: String = FishData.current_item
		_update_catch_label()
		_update_eq_button()
		status_label.text = " "
		_set_state(State.SUCCESS)
		_stop_bob()
		var reel_tween: Tween = create_tween()
		reel_tween.tween_property(hook, "position", Vector2(FishData.HOOK_START_X, FishData.HOOK_START_Y), 0.6).set_ease(Tween.EASE_OUT)
		await reel_tween.finished
		hook.visible = false
		fish_label.text = "To %s" % [item] 
		fish_texture.texture = FishData.current_item_texture
		
		#var i = FishData.fish_name.find(FishData.current_fish, 0)
		#FishData.caught_count[i] += 1
		
		SaveProgress._add_item(FishData.current_item_id)
		total_item = 0
		$ItemsEffect._refresh_effects()
		_update_catch_label()
		_update_eq_button()
		FishData._new_item_pull()
		await get_tree().create_timer(1.0).timeout
		fish_texture.texture = null
		_set_state(State.IDLE)
	
	
func _fail() -> void:
	_set_state(State.FAIL)
	_stop_bob()
	_active = false
	#tween_qte.kill()
	var reel_tween: Tween = create_tween()
	#reel_tween.tween_property(hook, "position:y", FishData.HOOK_START_Y, 0.6).set_ease(Tween.EASE_OUT)
	reel_tween.tween_property(hook, "position", Vector2(FishData.HOOK_START_X, FishData.HOOK_START_Y), 0.6).set_ease(Tween.EASE_OUT)
	await reel_tween.finished
	hook.visible = false
	_set_state(State.IDLE)
	
	
func _pick_fish() -> void:
	var total: int = 0
	for w: int in FishData.fish_weights:
		total += w
	var roll: int = randi() % total
	
	var cumulative: int = 0
	for i: int in FishData.fish_name.size():
		cumulative += FishData.fish_weights[i]
		if roll < cumulative:
			FishData.current_fish = FishData.fish_name[i]
			FishData.current_fish_index = i
			FishData.current_fish_weight = snappedf(randf_range(FishData.fish_min_weights[i], FishData.fish_max_weights[i]), 0.1)
			FishData.current_fish_time = randf_range(FishData.fishing_time_min[i], FishData.fishing_time_max[i])
			FishData.current_fish_rep = randi_range(FishData.fish_rep_min[i], FishData.fish_rep_max[i])
			FishData.current_fish_drawing = i
			return

	FishData.current_fish = FishData.fish_name[0]
	FishData.current_fish_index = 0
	FishData.current_fish_weight = snappedf(randf_range(FishData.fish_min_weights[0], FishData.fish_max_weights[0]), 0.1)
	FishData.current_fish_time = randf_range(FishData.fishing_time_min[0], FishData.fishing_time_max[0])
	FishData.current_fish_rep = randi_range(FishData.fish_rep_min[0], FishData.fish_rep_max[0])
	FishData.current_fish_drawing = 0
	
func _pick_item() -> void:
	print("przedmiot")
	
	var total: float = 0
	for i in range(FishData.items.size()):
		total += FishData.items[i].chance
	var roll: float = fmod(randf(), total)
	
	var cumulative: float = 0.0
	for i in range(FishData.pull_items.size()):
		cumulative += FishData.pull_items[i].chance
		if roll < cumulative:
			FishData.current_item = FishData.pull_items[i].name
			FishData.current_item_id = FishData.pull_items[i].id
			FishData.current_item_texture = FishData.pull_items[i].texture
			return
