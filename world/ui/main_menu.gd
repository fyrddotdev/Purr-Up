extends Node2D

enum ActivePanel {
	MAIN_MENU,
	LOGIN,
	LEADERBOARD,
	SETTINGS
}

# Initialize RegEx for userbox
var regex: RegEx = RegEx.new()

# Every panels
@onready var main_menu_panel: VBoxContainer = $GUI/MainMenu
@onready var login_panel: VBoxContainer = $GUI/Login

# Login nodes
@onready var user_box: LineEdit = $GUI/Login/MarginContainer/VBoxContainer/UserBox
@onready var pass_box: LineEdit = $GUI/Login/MarginContainer/VBoxContainer/PassBox

var curr_active_panel: ActivePanel
var active_node: Control

func _ready() -> void:
	# Connect all external signal first and do the transition at the same time
	TransitionLayer.transition_out()
	
	# Compile allowed only alphabets and numbers
	regex.compile("[^A-Za-z0-9_]")
	
	# Change the active panel based on login status
	curr_active_panel = ActivePanel.MAIN_MENU if BackendManager.is_logged_in else ActivePanel.LOGIN
	active_node = main_menu_panel
	update_panel()

func update_panel() -> void:
	var tween: Tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_SINE)
	
	match curr_active_panel:
		ActivePanel.LOGIN:
			print(active_node)
			tween.tween_property(active_node, "position:x", -320, .5)
			tween.tween_property(login_panel, "position:x", 0, 1)
			await tween.finished
			active_node = login_panel
		ActivePanel.MAIN_MENU:
			tween.tween_property(active_node, "position:x", -320, .5)
			tween.tween_property(main_menu_panel, "position:x", 0, 1)
			await tween.finished
			active_node = main_menu_panel
	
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
