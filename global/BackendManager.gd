extends Node

var is_logged_in: bool

# Signals
signal on_auth_responses(success: bool, message_literal: String)
signal on_logout()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Automatically connect and check the session from talo
	Talo.player_auth.session_found.connect(_on_session_occured.bind(true))
	Talo.player_auth.session_not_found.connect(_on_session_occured.bind(false))

func _on_session_occured(found: bool) -> void:
	var msg: String
	if found:
		is_logged_in = true
		msg = "Session found!"
	else:
		is_logged_in = false
		msg = "Session not found!"
	
	on_auth_responses.emit(found, msg)

# Authentication Manager
func auth_register(user: String, password: String) -> void:
	var res: PlayerAuthAPI.PlayerAuthResult = await Talo.player_auth.register(user, password)
	var success: bool
	var message_literal: String
	
	if not res.success:
		success = false
		match res.error.code:
			TaloPlayerAuthError.ErrorCode.IDENTIFIER_TAKEN:
				message_literal = "Username is already taken!"
			TaloPlayerAuthError.ErrorCode.IDENTIFIER_PROFANITY:
				message_literal = "Username contains inappropriate words!"
			TaloPlayerAuthError.ErrorCode.API_ERROR:
				message_literal = "Oops!... looks like our services is down!"
			_:
				message_literal = res.error.message
	else:
		is_logged_in = true
		success = true
		message_literal = "Register success!"
		
	on_auth_responses.emit(success, message_literal)

func auth_login(user: String, password: String) -> void:
	var res: PlayerAuthAPI.PlayerAuthResult = await Talo.player_auth.login(user, password)
	var success: bool
	var message_literal: String
	
	if not res.success:
		success = false
		match res.error.code:
			TaloPlayerAuthError.ErrorCode.INVALID_CREDENTIALS:
				message_literal = "Username or password is incorrect!"
			_:
				message_literal = res.error.message
	else:
		is_logged_in = true
		success = true
		message_literal = "Login success!"
		
	on_auth_responses.emit(success, message_literal)

func auth_logout() -> void:
	Talo.player_auth.logout()
	is_logged_in = false
	on_logout.emit()
