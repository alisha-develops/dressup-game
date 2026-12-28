extends Control

signal play_sound(sound_name: String)

@onready var look1_thought_anim = $"makeuproombg/look1-thought/AnimationPlayer"

func start_room() -> void:
	visible = true
	play_sound.emit("sparkle")
	look1_thought_anim.play("pop-in")
	get_tree().create_timer(0.8)
	play_sound.emit("yay")
