class_name GlobalEffectScript
extends AnimatedSprite2D

var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tween = get_tree().create_tween()
	tween.finished.connect(_on_tween_finished)

func cat_dead_effect() -> void:
	tween.tween_property(self, "position", Vector2(position.x, position.y - 30), 2)
	tween.parallel()
	tween.tween_property(self, "modulate:a", 0, 2)

func _on_tween_finished() -> void:
	queue_free()
	GameManager.go_to_main_menu()
