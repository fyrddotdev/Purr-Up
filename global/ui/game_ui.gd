class_name GameUI
extends Control

# Formatting
var score_formatting: String = "%010d"

# Nodes - Playing
@onready var score_container = $ScoreContainer
@onready var score_label = $ScoreContainer/ScoreLabel

func set_score_label(score: int) -> void:
	score_label.text = score_formatting % score

func check_for_state() -> void:
	match GameManager.game_state:
		GameManager.State.GAME_OVER:
			score_container.visible = false
