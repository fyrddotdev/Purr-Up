extends Control

@onready var code_box: LineEdit = $Panel/VBoxContainer/MarginContainer/HBoxContainer/CodeBox
@onready var new_pass_box: LineEdit = $Panel/VBoxContainer/MarginContainer/HBoxContainer/NewPassBox
@onready var status_label: Label = $Panel/VBoxContainer/Status

func _on_submit_btn_pressed() -> void:
	LoadingLayer.start_loading("Resetting password...")
	var res: PlayerAuthAPI.PlayerAuthResult = await Talo.player_auth.reset_password(code_box.text, new_pass_box.text)
	
	
	if res.success:
		BackendManager.password_reset_success.emit()
		DialogManager.color_rect.visible = false
		LoadingLayer.stop_loading()
		queue_free()
	else:
		status_label.text = res.error.message
		LoadingLayer.stop_loading()
