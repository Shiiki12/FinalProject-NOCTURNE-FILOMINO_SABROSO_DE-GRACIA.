extends TextureRect

@export var press_scale: float = 0.90
@export var animation_duration: float = 0.08

@export var normal_color: Color = Color("#FFFFFF")
@export var pressed_color: Color = Color("#FFD60A")

var original_scale: Vector2
var key_tween: Tween
var label_tween: Tween
var key_label: Label

func _ready() -> void:
	original_scale = scale
	pivot_offset = size / 2.0

	# Find the label inside this button.
	key_label = get_node_or_null("KeyLabel") as Label

	if key_label:
		key_label.add_theme_color_override(
			"font_color", normal_color
		)

func animate_press() -> void:
	if key_tween and key_tween.is_running():
		key_tween.kill()

	key_tween = create_tween()
	key_tween.tween_property(
		self, "scale",
		original_scale * press_scale,
		animation_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# Change the label to gold.
	change_label_color(pressed_color)

func animate_release() -> void:
	if key_tween and key_tween.is_running():
		key_tween.kill()

	key_tween = create_tween()
	key_tween.tween_property(
		self, "scale",
		original_scale,
		animation_duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Return the label to white.
	change_label_color(normal_color)

func change_label_color(target_color: Color) -> void:
	if not key_label:
		return

	if label_tween and label_tween.is_running():
		label_tween.kill()

	label_tween = create_tween()
	label_tween.tween_method(
		func(color: Color):
			key_label.add_theme_color_override("font_color", color),
		key_label.get_theme_color("font_color"),
		target_color,
		0.08
	)
