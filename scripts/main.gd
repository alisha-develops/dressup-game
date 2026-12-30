extends Node2D

@onready var intro = $intro
@onready var characters = $"intro/1St"
@onready var thought_label = $intro/thought/Label
@onready var thought_animation = $intro/thought/AnimationPlayer
@onready var move_curtains = $curtains/AnimationPlayer

@onready var cupboard_layer = $cupboardlayer
@onready var makeup_room = $makeuproom
@onready var market = $market

@onready var bg_music = $bg_music
@onready var cupboard_sound = $cupboard_sound
@onready var sparkle_sound = $sparkle_sound
@onready var pick_sound = $pick_sound
@onready var yay_sound = $yay

@onready var end = $end

var current_index = 0
var notes = ["i need to go to the bazar(market) today..", "first i have to get ready tho :3", "okay fine, let's check my cupboard!"]
var expressions = [preload("res://assets/sprites/1st.png"), preload("res://assets/sprites/2nd.png"), preload("res://assets/sprites/3rd.png")]

func _ready() -> void:
	$start.visible = true
	$intro.visible = false
	cupboard_layer.visible = false
	makeup_room.visible = false
	end.visible = false

	cupboard_layer.finished.connect(_on_cupboard_finished)
	cupboard_layer.play_sound.connect(_on_play_sound)
	makeup_room.play_sound.connect(_on_play_sound)
	makeup_room.finished.connect(_on_makeup_finished)
	market.play_sound.connect(_on_play_sound)
	market.finished.connect(_on_market_finished)

	thought_label.text = notes[current_index]
	characters.texture = expressions[current_index]
	thought_animation.play("pop-in")
	thought_animation.queue("float")

func _on_texture_rect_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		current_index += 1
		if current_index >= notes.size():
			move_curtains.play("close")
			await move_curtains.animation_finished
			intro.visible = false
			cupboard_layer.start_room()
			move_curtains.play("open")
			return

		thought_label.text = notes[current_index]
		characters.texture = expressions[current_index]
		thought_animation.stop()
		thought_animation.play("pop-in")
		thought_animation.queue("float")

func _on_cupboard_finished() -> void:
	move_curtains.play("close")
	await move_curtains.animation_finished
	cupboard_layer.visible = false
	makeup_room.start_room()
	move_curtains.play("open")

func _on_makeup_finished() -> void:
	move_curtains.play("close")
	await move_curtains.animation_finished
	makeup_room.visible = false
	market.start_room()
	move_curtains.play("open")

func _on_market_finished() -> void:
	move_curtains.play("close")
	await move_curtains.animation_finished
	market.visible = false
	end.visible = true
	sparkle_sound.play()
	move_curtains.play("open")

func _on_play_sound(sound_name: String) -> void:
	match sound_name:
		"sparkle": sparkle_sound.play()
		"pick": pick_sound.play()
		"cupboard": cupboard_sound.play()
		"yay": yay_sound.play()


func _on_texture_button_pressed() -> void:
	pick_sound.play()
	sparkle_sound.play()
	move_curtains.play("close")
	await move_curtains.animation_finished
	$start.visible = false
	intro.visible = true
	thought_label.text = notes[current_index]
	characters.texture = expressions[current_index]
	thought_animation.play("pop-in")
	thought_animation.queue("float")
	move_curtains.play("open")
	

func _on_replay_pressed() -> void:
	pick_sound.play()
	move_curtains.play("close")
	await move_curtains.animation_finished
	end.visible = false
	current_index = 0
	$start.visible = true
	intro.visible = false
	cupboard_layer.visible = false
	makeup_room.visible = false
	market.visible = false
	move_curtains.play("open")
