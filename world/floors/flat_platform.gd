extends StaticBody2D

var player: CharacterBody2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if player:
		# This condition make sure that the platform won't get delete-
		# while the position is greater than player position.
		if position.y > player.position.y:
			queue_free()
			# print("removing " + name)
