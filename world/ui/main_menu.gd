extends Node2D

func _ready() -> void:
	TransitionLayer.transition_out()


func _on_play_btn_pressed() -> void:
	if TransitionLayer.tween.is_running():
		return
	
	TransitionLayer.transition_in()
	await TransitionLayer.tween.finished
	get_tree().change_scene_to_file("res://world/plains_world.tscn")
	GameManager.set_state(GameManager.State.PLAYING)
