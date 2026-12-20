extends CharacterBody2D

const SPEED: float = 200.0
const JUMP_VELOCITY: float = -400.0
var curr_coyote_ms: float
var jump_remaining: int = 1

func _physics_process(delta: float) -> void:
	# Reset coyote timer here
	if is_on_floor() && curr_coyote_ms < 350.0:
		curr_coyote_ms = 250.0;
	
	if not is_on_floor():
		# Add the gravity.
		velocity += get_gravity() * delta
		
		# Subtract the coyote timer if is not on floor
		if curr_coyote_ms > 0:
			curr_coyote_ms -= delta * 1000.0
	else:
		jump_remaining = 1;
	
	# Handle jump.
	if Input.is_action_just_pressed("move_jump") and jump_remaining > 0:
		jump_remaining -= 1;
		if curr_coyote_ms > 0:
			velocity.y = JUMP_VELOCITY
		
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	move_and_slide()
