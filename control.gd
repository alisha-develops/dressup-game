extends Node2D

@onready var background = $background1
@onready var character = $"1St"

@onready var bubble = $TextureRect

var current_index = 0
var notes = ["i need to go to\nthe mall today..", "first i have to get\nready tho :3", "okay fine, let's check\nmy cupboard!"]

func _ready():
	$TextureRect/Label.custom_minimum_size.x = 180
	$TextureRect/Label.size.x = 180
	$TextureRect/AnimationPlayer.play("pop-in")
	await $TextureRect/AnimationPlayer.animation_finished
	$TextureRect/AnimationPlayer.play("float")
