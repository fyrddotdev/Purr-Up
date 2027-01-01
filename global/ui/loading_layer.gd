extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
@onready var info_label: Label = $Info
@onready var icon_texture: TextureRect = $Icon

func _ready() -> void:
	visible = true

func _process(delta: float) -> void:
	icon_texture.rotation += 2 * delta

func update_mouse_filter(is_active: bool) -> void:
	if is_active:
		color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func start_loading(info: String) -> void:
	icon_texture.rotation = 0
	info_label.text = info
	visible = true
	set_process(true)
	update_mouse_filter(true)

func stop_loading() -> void:
	visible = false
	set_process(false)
	update_mouse_filter(false)
