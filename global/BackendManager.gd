extends Node

var is_logged_in: bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Automatically connect and check the session from talo
	Talo.player_auth.session_found.connect(func(): is_logged_in = true)
	Talo.player_auth.session_not_found.connect(func(): is_logged_in = false)
	Talo.player_auth.start_session()
