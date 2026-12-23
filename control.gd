extends Node2D

@onready var background = $background1

var colors = [
	Color.MAGENTA,
	Color.SKY_BLUE,
	Color.LIGHT_GREEN,
	Color.ORANGE
]

var current_index = 0

func _ready():
	background.color = colors[current_index]

func _on_swap_button_pressed():
	current_index = (current_index + 1) % colors.size()
	background.color = colors[current_index]
