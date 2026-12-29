class_name GameUI
extends Control

# Formatting
var score_formatting: String = "%010d"

# Nodes - Playing
@onready var playing_node = $PlayingNode
@onready var score_container = $PlayingNode/ScoreContainer
@onready var score_label = $PlayingNode/ScoreContainer/ScoreLabel
@onready var bg_pause = $BGPause

func _process(_delta: float) -> void:
	# Check for pause shortcut
	if Input.is_action_just_pressed("ui_cancel"):
		_on_pause_btn_pressed()

func set_score_label(score: int) -> void:
	score_label.text = score_formatting % score

func check_for_state() -> void:
	match GameManager.game_state:
		GameManager.State.GAME_OVER:
			playing_node.visible = GameManager.State.GAME_OVER
		GameManager.State.PAUSING:
			bg_pause.visible = GameManager.State.PAUSING
		GameManager.State.PLAYING:
			bg_pause.visible = false

func set_paused(paused: bool) -> void:
	GameManager.set_state(GameManager.State.PAUSING if paused else GameManager.State.PLAYING)
	get_tree().paused = paused
	check_for_state()

func _on_pause_btn_pressed() -> void:
	set_paused(true)

func _on_continue_btn_pressed() -> void:
	set_paused(false)

func _on_home_btn_pressed() -> void:
	GameManager.go_to_main_menu()
	set_paused(false)
