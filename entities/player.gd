extends CharacterBody2D

# Enum state
enum collision_mode {
	WALK,
	IDLE
}

# Offest Cap Marker
@onready var cap_marker: Marker2D = $CapMarker
var cap_pos: Dictionary[StringName, Array] = {
	&"idle": [Vector2(5, -5), Vector2(5, -5), Vector2(5, -6), Vector2(5, -6), Vector2(5, -5), Vector2(5, -5), Vector2(5, -4), Vector2(5, -4), Vector2(5, -5), Vector2(5, -5)],
	&"jump": [Vector2(6, 0), Vector2(6, -7), Vector2(6, -11), Vector2(7, -8)],
	&"walk": [Vector2(6,-6), Vector2(6,-3), Vector2(6,-2), Vector2(6,0), Vector2(6,-7)],
	&"fall": [Vector2(7,-7), Vector2(7,-6)]
}

# This is for main menu
@export var is_display: bool = false

# Player stats
const SPEED_WALK: float = 230.0
const SPEED_CLIMB: float = 100.0
const JUMP_VELOCITY: float = -430.0
const CLIMB_VELOCITY: float = -200.0
var jump_remaining: int = 2

# For Camera purpose ( and maybe the scoring and game state system also )
var offset_height: int
var min_height: int
var current_height: int

# Player State
var is_climbing: bool = false

# Other Variables related to player
var climbable_walls_arr: Array

# Nodes
@onready var as2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var spawn_point: Marker2D = $Marker2D
@onready var spawn_particle: Marker2D = $ParticleSpawnMarker2D
@onready var camera: Camera2D = $Camera2D
@onready var raycast: RayCast2D = $RayCast2D
@onready var collision_idle: CollisionShape2D = $CollisionIdle
@onready var collision_walk: CollisionShape2D = $CollisionWalk
@onready var player_walk_particles: GlobalCustomParticleScript = $PlayerWalkParticles
var game_ui: GameUI

# Preload Scenes
@onready var jump_particle_scene: PackedScene = preload("res://world/particles/player_jump_particles.tscn")
@onready var dead_effect_scene: PackedScene = preload("res://world/effects/cat_dead_effect.tscn")

func _ready() -> void:
	if not is_display:
		# Connect all climbable walls detected in the scene
		climbable_walls_arr = get_tree().get_nodes_in_group("ClimbableWall")
		for i: Area2D in climbable_walls_arr:
			i.body_entered.connect(_on_player_enter_climbable_walls)
			i.body_exited.connect(_on_player_leave_climbable_walls)
			
		# Prevent the is_climbing state that return to true in the first time scene
		is_climbing = false
		
		# Set default collision mode
		switch_collision_mode(collision_mode.IDLE)
		
		# Get the GameUI node then assign to a variable 
		game_ui = get_tree().get_first_node_in_group("GameUI")
		
		# Initialize the game from GameManager
		GameManager.initialize_game()
	else:
		# Main menu state only
		as2d.play("idle")

func _process(_delta: float) -> void:
	var anim: StringName = as2d.animation
	var frame: int = as2d.frame
	
	if cap_pos.has(anim) and frame < cap_pos[anim].size():
		var offset: Vector2 = cap_pos[anim][frame]
		if as2d.flip_h:
			offset.x = -offset.x
		cap_marker.position = offset

func _physics_process(delta: float) -> void:
	if not is_display:
		# Signal
		GameManager.get_spawn_marker.emit(GameManager.ForMarkerType.PLATFORM, spawn_point)
		GameManager.get_spawn_marker.emit(GameManager.ForMarkerType.WALL, spawn_point)
		GameManager.get_spawn_marker.emit(GameManager.ForMarkerType.CLOUDS, spawn_point)
		
		if not is_on_floor():
			# Add the gravity.
			if not is_climbing:
				velocity += get_gravity() * delta
		else:
			# Set the offset_height value by self.position.y for the first time touching the ground
			if not offset_height:
				offset_height = int(position.y)
			
			# Reset the jump_remaining if touching ground
			jump_remaining = 2
		
		# Set the current height by subtract with first_height
		current_height = int(position.y) - offset_height
		
		# Set the min_height if the value is under current_height
		if current_height < min_height:
			min_height = current_height
			GameManager.set_score(abs(min_height / 100.0))
		# print(min_height, " < ", current_height, " | ", offset_height)
		
		# So here we go, we apply the bottom limit of the camera with min_height we calculated :3
		# this make the game state more easier to code!
		if position.y < 0:
			camera.limit_bottom = 520 + min_height
		
		# Handle jump.
		if GameManager.game_state != GameManager.State.GAME_OVER:
			if not is_climbing:
				if Input.is_action_just_pressed("move_jump"):
					if jump_remaining > 0:
						velocity.y = JUMP_VELOCITY
						jump_remaining -= 1
						
						# Spawning a Jumping Particles
						var instantiate: CPUParticles2D = jump_particle_scene.instantiate()
						instantiate.position = spawn_particle.position
						instantiate.emitting = true
						add_child(instantiate)
						
						# Resetting the animation here
						as2d.play("jump")
			else:
				if Input.is_action_pressed("move_jump"):
					velocity.y = CLIMB_VELOCITY
				elif Input.is_action_pressed("move_down"):
					velocity.y = -CLIMB_VELOCITY
				else:
					velocity.y = 0
			
		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		var direction := Input.get_axis("move_left", "move_right")
		if GameManager.game_state != GameManager.State.GAME_OVER:
			if direction:
				if not is_climbing:
					velocity.x = direction * SPEED_WALK
				else:
					velocity.x = direction * SPEED_CLIMB
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED_WALK)
				
			move_and_slide()
		
		# Emitting the walk particles here
		player_walk_particles.emitting = direction != 0 and is_on_floor()
		
		# Improved Sprite animation and collision handler
		var is_walking = direction != 0 and velocity.y == 0
		
		if not is_on_floor():
			if velocity.y < 0:
				if as2d.animation != "jump":
					as2d.play("jump")
			else:
				if as2d.animation != "fall":
					as2d.play("fall")
		elif is_walking:
			if as2d.animation != "walk":
				as2d.play("walk")
		else:
			if as2d.animation != "idle":
				as2d.play("idle")
		
		switch_collision_mode(
			collision_mode.WALK if is_walking else collision_mode.IDLE
		)
		
		# Sprite & particles facing handler
		if direction != 0:
			as2d.flip_h = direction < 0
			collision_idle.position.x = -5.0 if direction < 0 else 5.0
			player_walk_particles._walk_flip_h(direction > 0)
		
		# Update the score while go higher
		game_ui.set_score_label(GameManager.curr_score)
		
		# Game over statement
		# I'd probably never call any queue_free on this script
		# Cause dumb me, i put everything including camera system inside it lol
		# Maybe I think im just gonna put if-else statement on everywhere ( literally )
		if position.y > camera.limit_bottom + 64 and GameManager.game_state != GameManager.State.GAME_OVER:
			GameManager.set_state(GameManager.State.GAME_OVER)
			game_ui.check_for_state()
			trigger_dead()
		
		# Raycast detection
		if raycast.collide_with_bodies:
			var node: Jumpable = raycast.get_collider()
			if not node:
				return
			
			# Jump Boost
			if node.type == Jumpable.Type.JUMP_BOOST:
				if node.sprite.is_playing():
					return
				
				node.sprite.play()
				velocity.y = JUMP_VELOCITY * 2

func trigger_dead() -> void:
	var instantiate: GlobalEffectScript = dead_effect_scene.instantiate()
	instantiate.position = Vector2(position.x, position.y - 125)
	await get_tree().create_timer(1).timeout
	get_tree().current_scene.add_child(instantiate)
	instantiate.cat_dead_effect()

func switch_collision_mode(mode: collision_mode) -> void:
	match mode:
		collision_mode.WALK:
			collision_idle.disabled = true
			collision_walk.disabled = false
		collision_mode.IDLE:
			collision_idle.disabled = false
			collision_walk.disabled = true

func _on_player_enter_climbable_walls(body: Node2D) -> void:
	if body != self:
		return
	is_climbing = true
	velocity = Vector2.ZERO

func _on_player_leave_climbable_walls(body: Node2D) -> void:
	if body != self:
		return
	is_climbing = false
