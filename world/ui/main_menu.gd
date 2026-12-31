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

# GUI Node
@onready var gui_layer: CanvasLayer = $GUI

# Every panels
@onready var main_menu_panel: VBoxContainer = $GUI/MainMenu
@onready var profile_panel: VBoxContainer = $GUI/Profile
@onready var login_panel: VBoxContainer = $GUI/Login

# Profile nodes
@onready var username_label: Label = $GUI/Profile/MarginContainer/UsernameLabel

# Login nodes
@onready var user_box: LineEdit = $GUI/Login/MarginContainer/VBoxContainer/UserBox
@onready var pass_box: LineEdit = $GUI/Login/MarginContainer/VBoxContainer/PassBox
@onready var login_btn: Button = $GUI/Login/MarginContainer/VBoxContainer/HBoxContainer/LoginBtn
@onready var register_btn: Button = $GUI/Login/MarginContainer/VBoxContainer/HBoxContainer/RegisterBtn
@onready var error_label: Label = $GUI/Login/MarginContainer/VBoxContainer/ErrorLabel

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
	
	# Automatically connects all "BackButton" group nodes
	for n: Button in get_tree().get_nodes_in_group("BackButton"):
		n.pressed.connect(_on_back_btn_pressed)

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

func _on_play_btn_pressed() -> void:
	if TransitionLayer.tween.is_running():
		return
	
	TransitionLayer.transition_in()
	await TransitionLayer.tween.finished
	get_tree().change_scene_to_file("res://world/plains_world.tscn")
	GameManager.set_state(GameManager.State.PLAYING)

# Here we applied the allowed regex
func _on_user_box_text_changed(new_text: String) -> void:
	var old_caret: int = user_box.caret_column
	var cleaned_text: String = regex.sub(new_text, "", true)
	
	if cleaned_text != user_box.text:
		user_box.text = cleaned_text
		
		var removed_count: int = new_text.length() - cleaned_text.length()
		user_box.caret_column = maxi(0, old_caret - removed_count)

func _on_auth_responses(success: bool, message_literal: String) -> void:
	if success:
		curr_active_panel = ActivePanel.MAIN_MENU
		update_panel()
		username_label.text = BackendManager.username
	else:
		if message_literal == "Session not found!":
			curr_active_panel = ActivePanel.LOGIN
			update_panel()
		else:
			error_label.text = message_literal
		
		set_auth_input_state(false)

func _on_logout() -> void:
	curr_active_panel = ActivePanel.LOGIN
	update_panel()

func _on_login_btn_pressed() -> void:
	if not user_box.text or not pass_box.text:
		return
	
	BackendManager.auth_login(user_box.text, pass_box.text)
	set_auth_input_state(true)

func _on_register_btn_pressed() -> void:
	if not user_box.text or not pass_box.text:
		return
	
	BackendManager.auth_register(user_box.text, pass_box.text)
	set_auth_input_state(true)

func _on_logout_btn_pressed() -> void:
	BackendManager.auth_logout()

func _on_profile_btn_pressed() -> void:
	curr_active_panel = ActivePanel.PROFILE
	update_panel()

func _on_back_btn_pressed() -> void:
	curr_active_panel = ActivePanel.MAIN_MENU
	update_panel()

func set_auth_input_state(disabled: bool) -> void:
	user_box.editable = !disabled
	pass_box.editable = !disabled
	login_btn.disabled = disabled
	register_btn.disabled = disabled
