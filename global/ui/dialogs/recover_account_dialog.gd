extends Control

@onready var email_box: LineEdit = $Panel/VBoxContainer/MarginContainer/EmailBox
@onready var status_label: Label = $Panel/VBoxContainer/Status

func _on_submit_btn_pressed() -> void:
	if not email_box.text:
		return
		
	if not email_box.text.contains("@") or not email_box.text.contains("."):
		status_label.visible = true
		return
	
	LoadingLayer.start_loading("Submitting...")
	
	if (await Talo.player_auth.forgot_password(email_box.text)).success:
		BackendManager.forgot_password_success.emit()
		queue_free()
		DialogManager.color_rect.visible = false
		LoadingLayer.stop_loading()

func _on_cancel_btn_pressed() -> void:
	queue_free()
	DialogManager.color_rect.visible = false
