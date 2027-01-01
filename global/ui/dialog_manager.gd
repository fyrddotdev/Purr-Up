extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect

enum DialogList {
	RECOVER_ACCOUNT_SUBMIT,
	RECOVER_ACCOUNT_SUCCESS,
}

enum AlertDialogList {
	SIMPLE_ALERT_DIALOG,
}

@export var recover_account_submit_scene: PackedScene
@export var recover_account_success_scene: PackedScene

@export var simple_alert_dialog_scene: PackedScene

func _ready() -> void:
	color_rect.visible = false

func show_dialog(dialog: DialogList) -> void:
	color_rect.visible = true
	match dialog:
		DialogList.RECOVER_ACCOUNT_SUBMIT:
			var i: Control = recover_account_submit_scene.instantiate()
			add_child(i)
		DialogList.RECOVER_ACCOUNT_SUCCESS:
			var i: Control = recover_account_success_scene.instantiate()
			add_child(i)

func show_alert(dialog: AlertDialogList, ...args: Array) -> void:
	color_rect.visible = true
	match dialog:
		AlertDialogList.SIMPLE_ALERT_DIALOG:
			var i: Control = simple_alert_dialog_scene.instantiate()
			i.init(args[0], args[1])
			add_child(i)
