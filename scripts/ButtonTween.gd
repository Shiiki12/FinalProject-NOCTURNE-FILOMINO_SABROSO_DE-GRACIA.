
extends Node

var hover_scale: float = 1.06
var press_scale: float = 0.96
var animation_duration: float = 0.12

# Selected button scaling.
var selected_scale: float = 1.12
var selected_hover_scale: float = 1.18
var selected_press_scale: float = 1.08

var original_scales: Dictionary = {}
var active_tweens: Dictionary = {}
var selected_buttons: Dictionary = {}


func add_button(button: Button, visual_nodes: Array = []) -> void:
	if original_scales.has(button):
		return

	var nodes: Array = visual_nodes if not visual_nodes.is_empty() else [button]
	var scales: Dictionary = {}

	for node in nodes:
		if node is Control:
			scales[node] = node.scale
			node.pivot_offset = node.size / 2.0

	original_scales[button] = scales

	button.mouse_entered.connect(_on_button_hover.bind(button))
	button.mouse_exited.connect(_on_button_exit.bind(button))
	button.button_down.connect(_on_button_down.bind(button))
	button.button_up.connect(_on_button_up.bind(button))


func animate_button(button: Button, scale_factor: float, duration: float = -1.0) -> void:
	if not original_scales.has(button):
		return

	if active_tweens.has(button):
		var old_tween: Tween = active_tweens[button]
		if old_tween.is_running():
			old_tween.kill()

	var tween := create_tween()
	tween.set_parallel(true)
	active_tweens[button] = tween

	var scales: Dictionary = original_scales[button]
	var anim_duration: float = animation_duration if duration < 0.0 else duration

	for node in scales:
		if is_instance_valid(node):
			tween.tween_property(
				node,
				"scale",
				scales[node] * scale_factor,
				anim_duration
			).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_button_hover(button: Button) -> void:
	if selected_buttons.get(button, false):
		animate_button(button, selected_hover_scale)
	else:
		animate_button(button, hover_scale)


func _on_button_exit(button: Button) -> void:
	if selected_buttons.get(button, false):
		animate_button(button, selected_scale)
	else:
		animate_button(button, 1.0)


func _on_button_down(button: Button) -> void:
	if selected_buttons.get(button, false):
		animate_button(button, selected_press_scale, 0.06)
	else:
		animate_button(button, press_scale, 0.06)


func _on_button_up(button: Button) -> void:
	var hovered: bool = button.get_global_rect().has_point(
		button.get_global_mouse_position()
	)

	if selected_buttons.get(button, false):
		if hovered:
			animate_button(button, selected_hover_scale, 0.06)
		else:
			animate_button(button, selected_scale, 0.06)
	else:
		if hovered:
			animate_button(button, hover_scale, 0.06)
		else:
			animate_button(button, 1.0, 0.06)


func set_button_selected(button: Button, selected: bool) -> void:
	if not original_scales.has(button):
		return

	selected_buttons[button] = selected

	if selected:
		var hovered: bool = button.get_global_rect().has_point(
			button.get_global_mouse_position()
		)

		if hovered:
			animate_button(button, selected_hover_scale)
		else:
			animate_button(button, selected_scale)
	else:
		animate_button(button, 1.0)


func add_control(
	control: Control,
	custom_hover_scale: float = 1.06,
	custom_press_scale: float = 0.96,
	custom_duration: float = 0.12
) -> void:
	if original_scales.has(control):
		return

	var scales: Dictionary = {}
	scales[control] = control.scale
	control.pivot_offset = control.size / 2.0
	original_scales[control] = scales

	control.mouse_entered.connect(
		func():
			animate_control(control, custom_hover_scale, custom_duration)
	)

	control.mouse_exited.connect(
		func():
			animate_control(control, 1.0, custom_duration)
	)

	control.gui_input.connect(
		func(event: InputEvent):
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
				if event.pressed:
					animate_control(control, custom_press_scale, 0.06)
				elif control.get_global_rect().has_point(control.get_global_mouse_position()):
					animate_control(control, custom_hover_scale, 0.06)
				else:
					animate_control(control, 1.0, 0.06)
	)


func animate_control(
	control: Control,
	scale_factor: float,
	duration: float
) -> void:
	if not is_instance_valid(control):
		return

	if not original_scales.has(control):
		var new_scales: Dictionary = {}
		new_scales[control] = control.scale
		control.pivot_offset = control.size / 2.0
		original_scales[control] = new_scales

	if active_tweens.has(control):
		var old_tween: Tween = active_tweens[control]
		if old_tween.is_running():
			old_tween.kill()

	var tween := create_tween()
	active_tweens[control] = tween

	var scales: Dictionary = original_scales[control]

	for node in scales:
		if is_instance_valid(node):
			tween.tween_property(
				node,
				"scale",
				scales[node] * scale_factor,
				duration
			).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func animate_press_effect(button: Control) -> void:
	if not is_instance_valid(button):
		return

	var original_scale: Vector2 = button.scale

	animate_control(button, 0.94, 0.06)

	var timer := get_tree().create_timer(0.06)
	timer.timeout.connect(func():
		if is_instance_valid(button):
			animate_control_to_scale(
				button,
				original_scale,
				0.12
			)
	)


func animate_control_to_scale(
	control: Control,
	target_scale: Vector2,
	duration: float
) -> void:
	if not is_instance_valid(control):
		return

	if active_tweens.has(control):
		var old_tween: Tween = active_tweens[control]
		if old_tween.is_running():
			old_tween.kill()

	var tween := create_tween()
	active_tweens[control] = tween

	tween.tween_property(
		control,
		"scale",
		target_scale,
		duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
