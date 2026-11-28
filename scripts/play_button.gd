extends Button

@export var slant: float = 22.0
@export var panel_color: Color = Color("#0A0E27")
@export var border_color: Color = Color("#FF0000")
@export var border_width: float = 3.0

func _ready() -> void:
	flat = true
	add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_theme_color_override("font_color", Color.WHITE)
	add_theme_color_override("font_hover_color", Color("#FFD60A"))
	add_theme_font_size_override("font_size", 24)
	queue_redraw()

func _draw() -> void:
	var points := PackedVector2Array([
		Vector2(slant, 0),
		Vector2(size.x, 0),
		Vector2(size.x - slant, size.y),
		Vector2(0, size.y)
	])

	draw_colored_polygon(points, panel_color)

	for i in range(points.size()):
		draw_line(
			points[i],
			points[(i + 1) % points.size()],
			border_color,
			border_width,
			true
		)
