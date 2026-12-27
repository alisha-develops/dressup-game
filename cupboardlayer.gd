extends Control

signal finished
signal play_sound(sound_name: String)

@onready var closed_drawer = $"cupboard/closed-drawer"
@onready var opened_drawer = $"cupboard/opened-drawer"
@onready var drawer_items = $"cupboard/drawer-items"
@onready var hanging_clothes = $"cupboard/hanging-clothes"
@onready var thought_label = $"cupboard/cupboard-thought/Label"
@onready var thought_anim = $"cupboard/cupboard-thought/AnimationPlayer"

var has_dress = false
var glow_color = Color(1.3, 1.3, 0.625, 1.0)
var default_color = Color(1.0, 1.0, 1.0)

func _ready() -> void:
	opened_drawer.visible = false
	drawer_items.visible = false

	closed_drawer.pressed.connect(_on_closeddrawer_pressed)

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

func start_room() -> void:
	visible = true
	thought_label.text = "i'll wear pink and yellow combo today!"
	thought_anim.play("pop-in")
	play_sound.emit("sparkle")

func _glow_on(item) -> void:
	item.modulate = glow_color
	play_sound.emit("pick")

func _glow_off(item) -> void:
	item.modulate = default_color

func _on_closeddrawer_pressed() -> void:
	if not has_dress:
		return
	play_sound.emit("cupboard")
	closed_drawer.visible = false
	opened_drawer.visible = true
	drawer_items.visible = true

func _on_item_pressed(item) -> void:
	play_sound.emit("sparkle")
	item.visible = false

	if item.get_parent() == hanging_clothes:
		has_dress = true
		thought_anim.stop()
		thought_label.text = "now some jewelry!"
		thought_anim.play("pop-in")
		return

	if item.get_parent() == drawer_items:
		var remaining = 0
		for j in drawer_items.get_children():
			if j.visible:
				remaining += 1

		if remaining == 0:
			thought_anim.stop()
			thought_label.text = "let's try it on!"
			thought_anim.play("pop-in")
			await get_tree().create_timer(1.5).timeout
			finished.emit()

func _on_item_gui_input(event: InputEvent, item) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_item_pressed(item)
