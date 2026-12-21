extends Node

@onready var FlatPlatformScene = preload("res://world/floors/FlatPlatform.tscn")

signal get_platform_spawn_marker(marker: Marker2D)

var next_spawn_pos: float

func _ready() -> void:
	get_platform_spawn_marker.connect(on_get_platform_spawn_marker)

func spawn_random_platform() -> void:
	var lanes: Array[float] = [96.0, 256.0, 416.0, 560.0]
	lanes.shuffle()
	
	var count: Variant = min(randi_range(1, 3), lanes.size())
	for i in count:
		var platform: StaticBody2D = FlatPlatformScene.instantiate()
		platform.global_position = Vector2(
			lanes[i] + randf_range(-32.0, 32.0),
			next_spawn_pos + randf_range(-16.0, 32.0)
		)
		add_child(platform)

func on_get_platform_spawn_marker(marker: Marker2D) -> void:
	if next_spawn_pos == 0:
		next_spawn_pos = marker.global_position.y
	if marker.global_position.y < next_spawn_pos:
		next_spawn_pos = marker.global_position.y - randf_range(96,128)
		spawn_random_platform()
