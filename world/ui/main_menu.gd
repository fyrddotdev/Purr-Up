extends Node2D

enum ActivePanel {
	MAIN_MENU,
	LOGIN,
	LEADERBOARD,
	PROFILE,
	SETTINGS
}

var tween: Tween

# Initialize RegEx for userbox
var regex: RegEx = RegEx.new()

# Camera
var tween_camera: Tween
@onready var camera: Camera2D = $Camera2D

# GUI Node
@onready var gui_layer: CanvasLayer = $GUI
@onready var customize_gui_layer: CanvasLayer = $CustomizeGUI

# Right side nodes
@onready var customize_btn: Button = $GUI/CustomizeBtn
@onready var daily_high_score_panel: Panel = $GUI/DailyHighScorePanel

# Every panels
@onready var main_menu_panel: VBoxContainer = $GUI/MainMenu
@onready var profile_panel: VBoxContainer = $GUI/Profile
@onready var login_panel: VBoxContainer = $GUI/Login

# Profile nodes
@onready var username_label: Label = $GUI/Profile/MarginContainer/VBoxContainer/UsernameLabel

# Login nodes
@onready var login_title: Label = $GUI/Login/Title
@onready var login_desc: Label = $GUI/Login/Description
@onready var user_box: LineEdit = $GUI/Login/MarginContainer/VBoxContainer/UserBox
@onready var pass_box: LineEdit = $GUI/Login/MarginContainer/VBoxContainer/PassBox
@onready var email_box: LineEdit = $GUI/Login/MarginContainer/VBoxContainer/EmailBox
@onready var proceed_btn: Button = $GUI/Login/MarginContainer/VBoxContainer/HBoxContainer/ProceedBtn
@onready var register_btn: Button = $GUI/Login/MarginContainer/VBoxContainer/HBoxContainer/RegisterBtn
@onready var error_label: Label = $GUI/Login/MarginContainer/VBoxContainer/ErrorLabel
@onready var forgot_password_btn: Button = $GUI/Login/MarginContainer/VBoxContainer/ForgotPassBtn

var curr_active_panel: ActivePanel
var active_node: Control

func _ready() -> void:
	# Connect all external signal first and do the transition at the same time
	BackendManager.on_auth_responses.connect(_on_auth_responses)
	BackendManager.on_logout.connect(_on_logout)
	TransitionLayer.transition_out()
	
	# Compile allowed only alphabets and numbers in username
	regex.compile("[^A-Za-z0-9_]")
	
	if BackendManager.is_logged_in:
		curr_active_panel = ActivePanel.MAIN_MENU
		username_label.text = BackendManager.username
		update_panel()
	
	# Prevents gui from hiding because dev editor visibility changes
	for n: Control in gui_layer.get_children():
		if not n.visible:
			n.visible = true
	
	gui_layer.visible = true
	customize_btn.visible = false
	daily_high_score_panel.visible = false
	customize_gui_layer.visible = false
	
	# Automatically connects all "BackButton" group nodes
	for n: Button in get_tree().get_nodes_in_group("BackButton"):
		n.pressed.connect(_on_back_btn_pressed)
	
	# Make current camera
	camera.make_current()

func toogle_customize() -> void:
	if tween_camera and tween_camera.is_running():
		return
	
	tween_camera = create_tween()
	tween_camera.set_ease(Tween.EASE_IN_OUT)
	tween_camera.set_trans(Tween.TRANS_SINE)
	
	if camera.position.x == 320:
		gui_layer.visible = false
		tween_camera.tween_property(camera, "position:x", 640, 1.0)
		tween_camera.tween_callback(func(): customize_gui_layer.visible = true)
	elif camera.position.x == 640:
		customize_gui_layer.visible = false
		tween_camera.tween_property(camera, "position:x", 320, 1.0)
		tween_camera.tween_callback(func(): gui_layer.visible = true)

	

func update_panel() -> void:
	if tween and tween.is_running():
		return
	
	tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	
	# Return if tween is running, prevents any repeated action
	
	if not active_node:
		active_node = Control.new() # Prevent error object null
	
	match curr_active_panel:
		ActivePanel.LOGIN:
			tween.tween_property(active_node, "position:x", -320, .5)
			tween.tween_property(login_panel, "position:x", 0, 1)
			await tween.finished
			active_node = login_panel
		ActivePanel.MAIN_MENU:
			tween.tween_property(active_node, "position:x", -320, .5)
			tween.tween_property(main_menu_panel, "position:x", 0, 1)
			await tween.finished
			active_node = main_menu_panel
		ActivePanel.PROFILE:
			tween.tween_property(active_node, "position:x", -320, .5)
			tween.tween_property(profile_panel, "position:x", 0, 1)
			await tween.finished
			active_node = profile_panel
	
	tween.finished.connect(func(): tween = null, CONNECT_ONE_SHOT)

# Panel
func _on_play_btn_pressed() -> void:
	if TransitionLayer.tween.is_running():
		return
	
	TransitionLayer.transition_in()
	await TransitionLayer.tween.finished
	get_tree().change_scene_to_file("res://world/plains_world.tscn")
	GameManager.set_state(GameManager.State.PLAYING)


func _on_profile_btn_pressed() -> void:
	curr_active_panel = ActivePanel.PROFILE
	update_panel()

func _on_back_btn_pressed() -> void:
	curr_active_panel = ActivePanel.MAIN_MENU
	update_panel()


# All of the authentication system from front end occured here!
# Here we applied the allowed regex
func _on_user_box_text_changed(new_text: String) -> void:
	var old_caret: int = user_box.caret_column
	var cleaned_text: String = regex.sub(new_text, "", true)
	
	if cleaned_text != user_box.text:
		user_box.text = cleaned_text
		
		var removed_count: int = new_text.length() - cleaned_text.length()
		user_box.caret_column = maxi(0, old_caret - removed_count)

func _on_auth_responses(success: bool, message_literal: String) -> void:
	LoadingLayer.stop_loading()
	if success:
		curr_active_panel = ActivePanel.MAIN_MENU
		update_panel()
		username_label.text = BackendManager.username
		customize_btn.visible = true
		daily_high_score_panel.visible = true
	else:
		if message_literal == "Session not found!":
			curr_active_panel = ActivePanel.LOGIN
			update_panel()
		else:
			error_label.text = message_literal
		

func _on_logout() -> void:
	curr_active_panel = ActivePanel.LOGIN
	update_panel()

func _on_proceed_btn_pressed() -> void:
	if not user_box.text or not pass_box.text:
		return
	
	if register_btn.button_pressed:
		if not email_box.text:
			return
		
		
		LoadingLayer.start_loading("Registering...")
		BackendManager.auth_register(user_box.text, pass_box.text, email_box.text)
	else:
		LoadingLayer.start_loading("Logging in...")
		BackendManager.auth_login(user_box.text, pass_box.text)

func _on_register_btn_toggled(toggled_on: bool) -> void:
	email_box.clear()
	email_box.visible = toggled_on
	forgot_password_btn.visible = !toggled_on
	
	login_title.text = "REGISTER" if toggled_on else "LOGIN"
	login_desc.text = "Create a new account to play!" if toggled_on else "Log in before starting the game!"

func _on_forgot_pass_btn_pressed() -> void:
	DialogManager.show_dialog(DialogManager.DialogList.RECOVER_ACCOUNT_SUBMIT)

func _on_logout_btn_pressed() -> void:
	BackendManager.auth_logout()

func _on_customize_btn_pressed() -> void:
	toogle_customize()
