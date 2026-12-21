extends CharacterBody2D

# Player stats
var SPEED_WALK: float = 250.0
var SPEED_CLIMB: float = 100.0
const JUMP_VELOCITY: float = -400.0
const CLIMB_VELOCITY: float = -200.0
var curr_coyote_ms: float
var jump_remaining: int = 2

# Player State
var is_climbing: bool = false

# Other Variables related to player
var climbable_walls_arr: Array

# Nodes
@onready var sprite: Sprite2D = $Sprite2D
@onready var spawn_platform: Marker2D = $Marker2D

func _ready() -> void:
	# Connect all climbable walls detected in the scene
	climbable_walls_arr = get_tree().get_nodes_in_group("ClimbableWall")
	for i: Area2D in climbable_walls_arr:
		i.body_entered.connect(_on_player_enter_climbable_walls)
		i.body_exited.connect(_on_player_leave_climbable_walls)

	# Prevent the is_climbing state that return to true in the first time scene
	is_climbing = false

func _physics_process(delta: float) -> void:
	# Signal
	GameManager.get_platform_spawn_marker.emit(spawn_platform)
	
	# Reset coyote timer here
	if is_on_floor() && curr_coyote_ms < 350.0:
		curr_coyote_ms = 250.0;
	
	if not is_on_floor():
		
		# Add the gravity.
		if not is_climbing:
			velocity += get_gravity() * delta
		
		# Subtract the coyote timer if is not on floor
		if curr_coyote_ms > 0:
			curr_coyote_ms -= delta * 1000.0
	else:
		jump_remaining = 1;
	
	# Handle jump.
	if not is_climbing:
		if Input.is_action_just_pressed("move_jump") and jump_remaining > 0:
			jump_remaining -= 1;
			if curr_coyote_ms > 0:
				velocity.y = JUMP_VELOCITY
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
	if direction:
		if not is_climbing:
			velocity.x = direction * SPEED_WALK
		else:
			velocity.x = direction * SPEED_CLIMB
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED_WALK)
		
	move_and_slide()
	
	# Sprite facing handler
	if Input.is_action_just_pressed("move_left"):
		sprite.flip_h = true
	elif Input.is_action_just_pressed("move_right"):
		sprite.flip_h = false

func _on_player_enter_climbable_walls(body: Node2D) -> void:
	if body != self:
		return
	is_climbing = true
	velocity = Vector2.ZERO

func _on_player_leave_climbable_walls(body: Node2D) -> void:
	if body != self:
		return
	is_climbing = false
