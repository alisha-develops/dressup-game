extends Control

signal play_sound(sound_name: String)
signal finished

@onready var thought = $"marketbg/market-thought/Label"
@onready var character = $"marketbg/mall-looks"

var moments = [
	{ "text": "ooh the bazar (market) is so lively today!",
	"expression": preload("res://assets/sprites/mall look 1.png")},
	{ "text": "wait... look at those dresses hanging over there!",
	"expression": preload("res://assets/sprites/mall look 2.png")},
	{ "text": "let's buy them and go home to try them on! :D",
	"expression": preload("res://assets/sprites/mall look 3.png")},
]

var state = 0

func _ready() -> void:
	visible = false

func start_room():
	visible = true
	state = 0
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
	else:
		print("bazar done!")
		finished.emit()
		
func _input(event):
	if visible and event is InputEventMouseButton and event.pressed:
		next_step()
