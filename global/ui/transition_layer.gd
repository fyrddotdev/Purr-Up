extends CanvasLayer

# And yes, I’m the one who wrote this code 

@onready var color_rect: ColorRect = $ColorRect
var tween: Tween

func _ready() -> void:
	visible = true # Force this node to always visible

func update_mouse_filter(is_active: bool) -> void:
	if is_active:
		color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func transition_in() -> void:
	if tween and tween.is_valid():
		tween.kill()
		print("killed")
	
	print("trigerred")
	
	tween = create_tween()
	tween.tween_property(color_rect, "material:shader_parameter/circle_size", 0.0, 0.75)
	
	await tween.finished
	print("finished")
	update_mouse_filter(true)
	_on_tween_finished()

func transition_out() -> void:
	if tween and tween.is_valid():
		tween.kill()
	
	tween = create_tween()
	tween.tween_property(color_rect, "material:shader_parameter/circle_size", 1.05, 0.75)
	
	await tween.finished
	update_mouse_filter(true)
	_on_tween_finished()

func _on_tween_finished() -> void:
	update_mouse_filter(false)
