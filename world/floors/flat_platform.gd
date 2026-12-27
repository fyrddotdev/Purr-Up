extends StaticBody2D

var player: CharacterBody2D
var marker: Marker2D

@onready var spring_scene: PackedScene = preload("res://world/jumpable/spring_boost.tscn")


func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	
	marker =$Marker2D
	
	var weight = randi_range(0, GameManager.MAX_WEIGHT)
	for i: int in GameManager.j_weight.keys():
		if weight <= i:
			match GameManager.j_weight.get(i):
				"jump_spring":
					var node: Jumpable = spring_scene.instantiate()
					node.position.y = marker.position.y
					add_child(node)

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if player:
		# This condition make sure that the platform won't get delete-
		# while the position is greater than player position.
		if position.y > player.position.y:
			queue_free()
			# print("removing " + name)
