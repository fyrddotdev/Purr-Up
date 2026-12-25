class_name GlobalCustomParticleScript
extends CPUParticles2D

@export var auto_queue_free: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	finished.connect(_on_particle_finished)

func _on_particle_finished() -> void:
	if auto_queue_free:
		queue_free()

# Walk Particles Defined function

func _walk_flip_h(condition: bool) -> void:
	if condition:
		direction.x = -200
	else:
		direction.x = 200
