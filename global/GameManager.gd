extends Node

@onready var FlatPlatformScene = preload("res://world/floors/FlatPlatform.tscn")

signal get_platform_spawn_marker(marker: Marker2D)

var next_spawn_pos: float

func _ready() -> void:
	get_platform_spawn_marker.connect(on_get_platform_spawn_marker)

func spawn_random_platform() -> void:
	for i in randi_range(1,2):
		var instantiate: StaticBody2D = FlatPlatformScene.instantiate()
		instantiate.global_position = Vector2(randf_range(32, 608), next_spawn_pos)
		add_child(instantiate)

func on_get_platform_spawn_marker(marker: Marker2D) -> void:
	if next_spawn_pos == 0:
		next_spawn_pos = marker.global_position.y
	if marker.global_position.y < next_spawn_pos:
		next_spawn_pos = marker.global_position.y - randf_range(40,70)
		print(next_spawn_pos, " , ", marker.global_position.y)
		spawn_random_platform()
