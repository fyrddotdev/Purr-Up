extends Control

@onready var title_label: Label = $Panel/VBoxContainer/Title
@onready var message_label: Label = $Panel/VBoxContainer/Message

func init(title: String, message: String) -> void:
	title_label.text = title
	message_label.text = message

func _on_yes_btn_pressed() -> void:
	queue_free()
	DialogManager.color_rect.visible = false
