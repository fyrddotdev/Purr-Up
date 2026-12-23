extends Node

enum for_marker_type {
	WALL,
	PLATFORM
}

@onready var FlatPlatformScene = preload("res://world/floors/FlatPlatform.tscn")
@onready var WallsScene = preload("res://world/walls/walls.tscn")

signal get_spawn_marker(type: for_marker_type, marker: Marker2D)

var next_platform_spawn_pos: float
var next_wall_spawn_pos: float

func _ready() -> void:
	get_spawn_marker.connect(on_get_spawn_marker)

func spawn_random_platform() -> void:
	var lanes: Array[float] = [116.0, 256.0, 416.0, 540.0]
	lanes.shuffle()
	
	var count: Variant = min(randi_range(1, 3), lanes.size())
	for i in count:
		var platform: StaticBody2D = FlatPlatformScene.instantiate()
		platform.global_position = Vector2(
			lanes[i] + randf_range(-16.0, 16.0),
			next_platform_spawn_pos + randf_range(-16.0, 32.0)
		)
		add_child(platform)
		print("platform spawned")

func spawn_walls() -> void:
	var walls: Node2D = WallsScene.instantiate()
	walls.global_position = Vector2(
		640.0 / 2.0,
		next_wall_spawn_pos)
	add_child(walls)
	print("walls spawned")
	

func on_get_spawn_marker(type: for_marker_type, marker: Marker2D) -> void:
	match type:
		for_marker_type.PLATFORM:
			if next_platform_spawn_pos == 0:
				next_platform_spawn_pos = marker.global_position.y
			if marker.global_position.y < next_platform_spawn_pos:
				next_platform_spawn_pos = marker.global_position.y - randf_range(96,128)
				spawn_random_platform()
		for_marker_type.WALL:
			if next_wall_spawn_pos == 0:
				next_wall_spawn_pos = marker.global_position.y
			if marker.global_position.y < next_wall_spawn_pos:
				next_wall_spawn_pos = marker.global_position.y - 320
				spawn_walls()
