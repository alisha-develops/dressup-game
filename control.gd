extends Node2D

@onready var background = $background1
@onready var character = $"1St"
@onready var bubble = $TextureRect

var current_index = 0
var notes = ["i need to go to the mall today..", "first i have to get ready tho :3", "okay fine, let's check my cupboard!"]
var expressions = [
	preload("res://assets/sprites/1st.png"),
	preload("res://assets/sprites/2nd.png"),
	preload("res://assets/sprites/3rd.png")
]

func _ready():
	$TextureRect/Label.text = notes[current_index]
	character.texture = expressions[current_index]
	$TextureRect/AnimationPlayer.play("pop-in")
	$TextureRect/AnimationPlayer.queue("float")

func _on_texture_rect_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		current_index += 1
		if current_index >= notes.size():
			current_index = 0
		$TextureRect/Label.text = notes[current_index]
		character.texture = expressions[current_index]

		$TextureRect/AnimationPlayer.stop()
		$TextureRect/AnimationPlayer.play("pop-in")
		$TextureRect/AnimationPlayer.queue("float")
