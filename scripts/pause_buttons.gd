extends VBoxContainer

@export var hover_scale: float = 1.06
@export var animation_duration: float = 0.12

var original_scales: Dictionary = {}
var active_tweens: Dictionary = {}

func _ready() -> void:
	for child in get_children():
		if child is Button:
			original_scales[child] = child.scale
			child.pivot_offset = child.size / 2.0
			child.mouse_entered.connect(_on_button_hover.bind(child))
			child.mouse_exited.connect(_on_button_exit.bind(child))
			child.button_down.connect(_on_button_down.bind(child))
			child.button_up.connect(_on_button_up.bind(child))

func animate_button(button: Button, target_scale: Vector2) -> void:
	if active_tweens.has(button):
		active_tweens[button].kill()

	var tween := create_tween()
	active_tweens[button] = tween
	tween.tween_property(
		button,
		"scale",
		target_scale,
		animation_duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_button_hover(button: Button) -> void:
	animate_button(
		button,
		original_scales[button] * hover_scale
	)

func _on_button_exit(button: Button) -> void:
	animate_button(button, original_scales[button])

func _on_button_down(button: Button) -> void:
	animate_button(
		button,
		original_scales[button] * 0.94
	)

func _on_button_up(button: Button) -> void:
	if button.get_global_rect().has_point(
		button.get_global_mouse_position()
	):
		animate_button(
			button,
			original_scales[button] * hover_scale
		)
	else:
		animate_button(button, original_scales[button])
