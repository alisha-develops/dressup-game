extends Node2D

@onready var intro = $intro
@onready var backgrounds = $intro/background1
@onready var characters = $"intro/1St"
@onready var thought = $intro/thought
@onready var thought_label = $intro/thought/Label
@onready var thought_animation = $intro/thought/AnimationPlayer
@onready var move_curtains = $curtains/AnimationPlayer

@onready var cupboard_layer = $cupboardlayer
@onready var closed_drawer = $"cupboardlayer/cupboard/closed-drawer"
@onready var opened_drawer = $"cupboardlayer/cupboard/opened-drawer"
@onready var drawer_items = $"cupboardlayer/cupboard/drawer-items"
@onready var hanging_clothes = $"cupboardlayer/cupboard/hanging-clothes"

@onready var bg_music = $bg_music
@onready var cupboard_sound = $cupboard_sound
@onready var sparkle_sound = $sparkle_sound
@onready var pick_sound = $pick_sound

@onready var cupboard_thought = $"cupboardlayer/cupboard/cupboard-thought"
@onready var cupboard_thought_label = $"cupboardlayer/cupboard/cupboard-thought/Label"
@onready var cupboard_thought_anim = $"cupboardlayer/cupboard/cupboard-thought/AnimationPlayer"

var current_index = 0
var notes = ["i need to go to the mall today..", "first i have to get ready tho :3", "okay fine, let's check my cupboard!"]
var expressions = [ preload("res://assets/sprites/1st.png"), preload("res://assets/sprites/2nd.png"), preload("res://assets/sprites/3rd.png")]

var has_dress = false
var jewelry_picked = 0

var glow_color = Color(1.3, 1.3, 1.3)
var default_color = Color(1.0, 1.0, 1.0)

func _ready():
	intro.visible = true
	cupboard_layer.visible = false
	opened_drawer.visible = false
	drawer_items.visible = false
	
	thought_label.text = notes[current_index]
	characters.texture = expressions[current_index]
	thought_animation.play("pop-in")
	thought_animation.queue("float")
	
	var grabbable_items = drawer_items.get_children() + hanging_clothes.get_children()
	var glowy_things = [closed_drawer] + grabbable_items
	
	for item in glowy_things:
		item.mouse_entered.connect(_glow_on.bind(item))
		item.mouse_exited.connect(_glow_off.bind(item))
		
	for item in grabbable_items:
		if item is TextureButton:
			item.pressed.connect(_on_item_pressed.bind(item))
		else:
			item.gui_input.connect(_on_item_gui_input.bind(item))

func _on_texture_rect_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		current_index += 1
		if current_index >= notes.size():
			move_curtains.play("close")
			await move_curtains.animation_finished
			intro.visible = false
			cupboard_layer.visible = true
			move_curtains.play("open")
			cupboard_thought_label.text = "i'll wear pink and yellow combo today!"
			cupboard_thought_anim.play("pop-in")
			
			sparkle_sound.play()
			return

		thought_label.text = notes[current_index]
		characters.texture = expressions[current_index]

		thought_animation.stop()
		thought_animation.play("pop-in")
		thought_animation.queue("float")

func _glow_on(item) -> void:
	item.modulate = glow_color
	pick_sound.play()

func _glow_off(item) -> void:
	item.modulate = default_color

func _on_closeddrawer_mouse_entered() -> void:
	closed_drawer.modulate = glow_color

func _on_closeddrawer_mouse_exited() -> void:
	closed_drawer.modulate = default_color

func _on_closeddrawer_pressed() -> void:
	cupboard_sound.play()
	closed_drawer.visible = false
	opened_drawer.visible = true
	drawer_items.visible = true

func _on_item_pressed(item) -> void:
	sparkle_sound.play()
	item.visible = false

	if item.get_parent() == hanging_clothes:
		has_dress = true
	elif item.get_parent() == drawer_items:
		jewelry_picked += 1

	var all_jewelry_picked = jewelry_picked >= drawer_items.get_child_count()

	cupboard_thought_anim.stop()
	if has_dress and not all_jewelry_picked:
		cupboard_thought_label.text = "now some jewelry!"
		cupboard_thought_anim.play("pop-in")
	elif all_jewelry_picked and not has_dress:
		cupboard_thought_label.text = "now pick a dress!"
		cupboard_thought_anim.play("pop-in")
	elif has_dress and all_jewelry_picked:
		cupboard_thought_label.text = "let's try it on!"
		cupboard_thought_anim.play("pop-in")
		await get_tree().create_timer(1.5).timeout
		move_curtains.play("close")
		await move_curtains.animation_finished

func _on_item_gui_input(event: InputEvent, item) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_item_pressed(item)
