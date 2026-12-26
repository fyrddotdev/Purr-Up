extends AnimatedSprite2D

enum Size {
	SMALL,
	BIG
}

var speed: float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize()
	var size: Size = randi_range(0, 1) as Size# 0 = small, 1 = big
	animation = "big" if size == Size.BIG else "small"
	
	var total_frame: int = sprite_frames.get_frame_count(animation)
	
	frame = randi_range(0, total_frame)
	flip_h = randi_range(0,1)
	var r_scl: int = randi_range(1,3)
	scale = Vector2(r_scl, r_scl)

func _process(delta: float) -> void:
	position.x += delta * speed

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	var player: CharacterBody2D = get_tree().get_first_node_in_group("Player")
	
	if position.y > player.position.y:
		remove_from_group("Clouds")
		queue_free()
		print("destroyed")

func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	speed = randf_range(1, 10)
	print("start", " : ", name)
