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

# This weight is intended for spawning objects that can be jumped over
const MAX_WEIGHT: int = 2000
var j_weight: Dictionary = {
	100: "jump_spring"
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
	initialize_game()

# For game state
func set_score(score: int) -> void:
	curr_score = score
	if curr_score > high_score:
		high_score = curr_score

func set_state(state: State) -> void:
	game_state = state

func initialize_game() -> void:
	if game_state == State.PLAYING:
		for i in randi_range(5,10):
			var clouds: AnimatedSprite2D = CloudsScene.instantiate()
			var pos_x = randf_range(64, 640-64)
			var pos_y = randf_range(-300, 200.0)
			clouds.global_position = Vector2(pos_x, pos_y)
			get_tree().current_scene.get_node("CloudParallax").add_child(clouds)

func restart_game() -> void:
	# tween first before reloading the game
	var tween_out: Tween = get_tree().create_tween()
	var before_fade_rect: ColorRect = get_tree().get_first_node_in_group("GameUI").get_node("FadeRect")
	before_fade_rect.visible = true # To fix black flickering on screen 
	
	tween_out.tween_property(before_fade_rect, "color:a", 1, 1)
	# Wait for tween to finish then reload the scene and reset all variables
	await tween_out.finished
	before_fade_rect.visible = false # To fix black flickering on screen 
	game_state = State.PLAYING
	curr_score = 0
	next_platform_spawn_pos = 0
	next_wall_spawn_pos = 0
	next_clouds_spawn_pos = 0
	get_tree().reload_current_scene()
	
	await get_tree().process_frame
	while get_tree().get_first_node_in_group("GameUI") == null:
		await get_tree().process_frame
	
	var after_fade_rect: ColorRect = get_tree().get_first_node_in_group("GameUI").get_node("FadeRect")
	after_fade_rect.visible = true # To fix black flickering on screen
	after_fade_rect.color.a = 1.0
	
	var tween_in: Tween = get_tree().create_tween()
	tween_in.tween_property(after_fade_rect, "color:a", 0.0, 1.0)
	await tween_in.finished
	after_fade_rect.visible = false # To fix black flickering on screen 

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
	
	for i in randi_range(3,8):
		var clouds: AnimatedSprite2D = CloudsScene.instantiate()
		var pos_x = randf_range(64, 640-64)
		var exact_y = next_clouds_spawn_pos + 150
		clouds.global_position = Vector2(pos_x, randf_range(exact_y - 200, exact_y))
		get_tree().current_scene.get_node("CloudParallax").add_child(clouds)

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
