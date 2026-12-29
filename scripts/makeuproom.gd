extends Control

signal play_sound(sound_name: String)
signal finished

@onready var look1_thought_anim = $"makeuproombg/look1-thought/AnimationPlayer"

func start_room() -> void:
	visible = true
	play_sound.emit("sparkle")
	look1_thought_anim.play("pop-in")
	await get_tree().create_timer(0.8).timeout
	play_sound.emit("yay")

func _input(event):
	if visible and event is InputEventMouseButton and event.pressed:
		finished.emit()
