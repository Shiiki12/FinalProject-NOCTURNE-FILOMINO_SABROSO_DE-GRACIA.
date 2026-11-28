
extends CanvasLayer

var fps_label: Label


func _ready() -> void:
	layer = 10

	# Create the FPS label.
	fps_label = Label.new()
	fps_label.name = "FPSLabel"

	# Position.
	fps_label.position = Vector2(20, 0)

	# Prevent the label from blocking mouse clicks.
	fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Text appearance.
	fps_label.add_theme_font_size_override("font_size", 18)
	fps_label.add_theme_color_override("font_color", Color("#FFD60A"))
	fps_label.add_theme_color_override("font_outline_color", Color("#0A0E27"))
	fps_label.add_theme_constant_override("outline_size", 4)

	add_child(fps_label)

	# Apply saved setting.
	fps_label.visible = GameData.fps_display_enabled


func _process(_delta: float) -> void:
	if is_instance_valid(fps_label):
		# Update visibility from Settings.
		fps_label.visible = GameData.fps_display_enabled

		# Update FPS.
		if fps_label.visible:
			fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
