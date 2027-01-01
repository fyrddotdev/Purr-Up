extends Node

var is_logged_in: bool
var username: String

# Signals
signal on_auth_responses(success: bool, message_literal: String)
signal forgot_password_success
signal password_reset_success
signal on_logout()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Automatically connect and check the session from talo
	Talo.players.identified.connect(_on_player_identified)
	Talo.players.identification_failed.connect(func(err: TaloIdentifyError): LoadingLayer.start_loading("Identification error!, code :" + str(err.code)))
	Talo.player_auth.session_found.connect(_on_session_occured.bind(true))
	Talo.player_auth.session_not_found.connect(_on_session_occured.bind(false))
	Talo.connection_lost.connect(func(): LoadingLayer.start_loading("Connection lost, reconnecting..."))
	Talo.connection_restored.connect(func(): LoadingLayer.stop_loading())
	
	# Custom signal
	forgot_password_success.connect(_on_forgot_password_success)
	password_reset_success.connect(_on_password_reset_success)
	
	Talo.player_auth.start_session()
	
	await get_tree().physics_frame
	LoadingLayer.start_loading("Connecting...")

func _on_player_identified(player_alias: TaloPlayerAlias) -> void:
	if player_alias != null:
		username = player_alias.display_name
		
	on_auth_responses.emit(true, "Session found!")

func _on_session_occured(found: bool) -> void:
	LoadingLayer.start_loading("Checking session...")
	var msg: String
	if found:
		is_logged_in = true
		msg = "Session found!"
	else:
		is_logged_in = false
		msg = "Session not found!"
		on_auth_responses.emit(false, msg)


# Authentication Manager

func _on_forgot_password_success() -> void:
	DialogManager.show_dialog(DialogManager.DialogList.RECOVER_ACCOUNT_SUCCESS)

func _on_password_reset_success() -> void:
	DialogManager.show_alert(DialogManager.AlertDialogList.SIMPLE_ALERT_DIALOG, "Reset success!", "Password reset successful, please log in again on the login page!")

func auth_register(user: String, password: String, email: String) -> void:
	var res: PlayerAuthAPI.PlayerAuthResult = await Talo.player_auth.register(user, password, email)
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
		await Talo.current_player.set_prop("playerChosenName", user)
		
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
