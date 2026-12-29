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
var move_speed = 220.0
var is_near_dress = false

func _ready() -> void:
	visible = false

func start_room():
	play_sound.emit("sparkle")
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
		finished.emit()
		
func _input(event):
	if visible and event is InputEventMouseButton and event.pressed:
		next_step()
		
func _process(delta) -> void:
	if not visible:
		return
		
	var direction = Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): direction.y -=1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): direction.y +=1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): direction.x -=1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): direction.x +=1
	
	character.position += direction.normalized() * move_speed * delta

	character.position.x = clamp(character.position.x, 120, 1050)
	character.position.y = clamp(character.position.y, 260, 520)
