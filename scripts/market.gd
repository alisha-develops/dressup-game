extends Control

signal play_sound(sound_name: String)
signal finished

@onready var thought = $"marketbg/player/market-thought/Label"
@onready var player = $marketbg/player
@onready var character = $"marketbg/player/mall-looks"
@onready var desi_dress = $"marketbg/desi-choice/HangingDesiDress"
@onready var desi_choice = $"marketbg/desi-choice"

var desi_jewelry: Array[TextureButton] = []
var jewelry_picked = 0

var moments = [
	{ "text": "ooh the market is so lively today! let's roam around :D",
	  "expression": preload("res://assets/sprites/step-backward.png") },
	{ "text": "wait... look at that dress hanging over there! let's go towards it!",
	  "expression": preload("res://assets/sprites/step-backward.png") },
]

var walk_frames = [
	preload("res://assets/sprites/step-forward.png"),
	preload("res://assets/sprites/step-backward.png"),
]

var desi_walk_frames = [
	preload("res://assets/sprites/in-desi-dress.png"),
	preload("res://assets/sprites/in-desi-dress2.png"),
]

var desi_idle = preload("res://assets/sprites/in-desi-dress.png")
var final_look = preload("res://assets/sprites/cultural look 1.png")

var walk_timer = 0.0
var walk_frame_index = 0
var walk_frame_speed = 0.08

var state = 0
var move_speed = 220.0
var is_near_dress = false
var has_dress = false

func _ready() -> void:
	visible = false
	for item in desi_choice.get_children():
		if item != desi_dress and item is TextureButton:
			desi_jewelry.append(item)
			item.pressed.connect(_pick_jewelry.bind(item))

func start_room():
	play_sound.emit("sparkle")
	visible = true
	state = 0
	has_dress = false
	jewelry_picked = 0
	desi_dress.visible = true
	desi_dress.modulate = Color(1, 1, 1)
	for item in desi_jewelry:
		item.visible = false
		item.modulate = Color(1, 1, 1)
	update_ui()
	
func update_ui():
	var moment = moments[state]
	thought.text = moment["text"]
	character.texture = moment["expression"]
	
func next_step():
	state += 1
	if state < moments.size():
		play_sound.emit("pick")
		update_ui()

		
func _input(event):
	if visible and state < moments.size() - 1 and event is InputEventMouseButton and event.pressed:
		next_step()
		
func _physics_process(delta) -> void:
	if not visible:
		return

	var direction = Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): direction.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): direction.y += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): direction.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): direction.x += 1

	player.velocity = direction.normalized() * move_speed
	player.move_and_slide()
	var all_jewelry_picked = jewelry_picked >= desi_jewelry.size()

	if all_jewelry_picked:
		walk_timer = 0.0
		character.texture = final_look
	elif direction != Vector2.ZERO:
		if not has_dress and state == 0:
			next_step()

		walk_timer += delta
		if walk_timer >= walk_frame_speed:
			walk_timer = 0.0
			walk_frame_index += 1
			var current_frames = desi_walk_frames if has_dress else walk_frames
			if walk_frame_index >= current_frames.size():
				walk_frame_index = 0
			character.texture = current_frames[walk_frame_index]
	else:
		walk_timer = 0.0
		if has_dress:
			character.texture = desi_idle
		else:
			character.texture = moments[state]["expression"]

	if not has_dress:
		var dress_center = desi_dress.global_position + (desi_dress.size / 2)
		var dist = player.global_position.distance_to(dress_center)

		if dist < 290:
			if not is_near_dress:
				is_near_dress = true
				desi_dress.modulate = Color(1.3, 1.3, 1.023, 1.0)
				thought.text = "ooh i love this! let me buy it & try it on"
		else:
			is_near_dress = false
			desi_dress.modulate = Color(1, 1, 1)
			
	elif not all_jewelry_picked:
		for item in desi_jewelry:
			if not item.visible:
				continue

			var item_center = item.global_position + (item.size / 2)
			var dist = player.global_position.distance_to(item_center)

			if dist < 290:
				if item.modulate == Color(1, 1, 1):
					item.modulate = Color(1.3, 1.3, 1.023, 1.0)
					thought.text = "there it is!"
			else:
				item.modulate = Color(1, 1, 1)
			
func _on_hanging_desi_dress_pressed() -> void:
	if not is_near_dress or has_dress:
		return

	has_dress = true
	desi_dress.visible = false
	for item in desi_jewelry:
		item.visible = true
	play_sound.emit("sparkle")
	thought.text = "woww!! i look GORG in this, i should find some matching jewelry around!!"
	character.texture = desi_idle

func _pick_jewelry(item: TextureButton) -> void:
	if not has_dress or item.modulate == Color(1, 1, 1):
		return

	item.visible = false
	item.modulate = Color(1, 1, 1)
	jewelry_picked += 1
	play_sound.emit("pick")

	if jewelry_picked >= desi_jewelry.size():
		play_sound.emit("yay")
		thought.text = "all dressed up! i love my look very much aaa"
		character.texture = final_look
		await get_tree().create_timer(4.0).timeout
		thought.text = "okay, time to go home!"
		await get_tree().create_timer(1.8).timeout
		finished.emit()
