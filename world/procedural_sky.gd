extends Sprite2D

# Referencing the player here
@export var player: CharacterBody2D
@export var max_altitude: float = 5000.0

@export var high: Color = Color("05070d")
@export var mid: Color = Color("163670")
@export var low: Color = Color("4da6ff")

@onready var texture_grad: GradientTexture2D = texture

var ratio: float

func _process(_delta: float) -> void:
	if not texture_grad or not texture_grad.gradient:
		return
	
	# Using -player.global_position.y turns upward travel into a 0.0 - 1.0 progress
	if player:
		ratio = clampf(-player.global_position.y / max_altitude, 0.0, 1.0)
	else:
		ratio = 0.0
	
	texture_grad.gradient.set_color(0, mid.lerp(high, ratio))
	texture_grad.gradient.set_color(1, low.lerp(mid, ratio))
