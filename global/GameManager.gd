extends Node

# Quick info :
# This script handle everything on the game, spawn system, gamestates, or even a scoring system
# happen here.

# Enum
enum State {
	GAME_OVER,
	PLAYING,
	PAUSING,
	NOT_PLAYING
}

enum ForMarkerType {
	WALL,
	PLATFORM,
	CLOUDS,
}

# Game stats
var curr_score: int = 0
var high_score: int = 0

var game_state: State = State.PLAYING

# Packed Scenes
@onready var FlatPlatformScene: PackedScene = preload("res://world/floors/FlatPlatform.tscn")
@onready var WallsScene: PackedScene = preload("res://world/walls/walls.tscn")
@onready var CloudsScene: PackedScene = preload("res://world/environtments/clouds.tscn")

signal get_spawn_marker(type: ForMarkerType, marker: Marker2D)

var next_platform_spawn_pos: float
var next_wall_spawn_pos: float
var next_clouds_spawn_pos: float

func _ready() -> void:
	get_spawn_marker.connect(on_get_spawn_marker)
	
	if game_state == State.PLAYING:
		for i in randi_range(8,15):
			var clouds: AnimatedSprite2D = CloudsScene.instantiate()
			var pos_x = randf_range(64, 640-64)
			var pos_y = randf_range(-300, 200.0)
			clouds.global_position = Vector2(pos_x, pos_y)
			get_tree().current_scene.get_node("Parallax2D").add_child(clouds)

# For game state
func set_score(score: int) -> void:
	curr_score = score
	if curr_score > high_score:
		high_score = curr_score

func set_state(state: State) -> void:
	game_state = state

# Umm... For spawning system hehe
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
		get_tree().current_scene.add_child(platform)

func spawn_walls() -> void:
	var walls: Node2D = WallsScene.instantiate()
	walls.global_position = Vector2(
		640.0 / 2.0,
		next_wall_spawn_pos)
	get_tree().current_scene.add_child(walls)

func spawn_clouds() -> void:
	var clouds_count: int = get_tree().get_nodes_in_group("Clouds").size()
	if clouds_count >= 50:
		return
	
	print(clouds_count)
	
	for i in randi_range(6,12):
		var clouds: AnimatedSprite2D = CloudsScene.instantiate()
		var pos_x = randf_range(64, 640-64)
		var exact_y = next_clouds_spawn_pos + 150
		clouds.global_position = Vector2(pos_x, randf_range(exact_y - 200, exact_y))
		get_tree().current_scene.get_node("Parallax2D").add_child(clouds)

func on_get_spawn_marker(type: ForMarkerType, marker: Marker2D) -> void:
	match type:
		ForMarkerType.PLATFORM:
			if next_platform_spawn_pos == 0:
				next_platform_spawn_pos = marker.global_position.y
			if marker.global_position.y < next_platform_spawn_pos:
				next_platform_spawn_pos = marker.global_position.y - randf_range(96,128)
				spawn_random_platform()
		ForMarkerType.WALL:
			if next_wall_spawn_pos == 0:
				next_wall_spawn_pos = marker.global_position.y
			if marker.global_position.y < next_wall_spawn_pos:
				next_wall_spawn_pos = marker.global_position.y - 320
				spawn_walls()
		ForMarkerType.CLOUDS:
			if next_clouds_spawn_pos == 0:
				next_clouds_spawn_pos = marker.global_position.y
			if marker.global_position.y < next_clouds_spawn_pos:
				next_clouds_spawn_pos = marker.global_position.y - 200
				spawn_clouds()
