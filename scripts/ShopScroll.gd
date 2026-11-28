
extends ScrollContainer

@export var hide_delay: float = 1.2
@export var fade_duration: float = 0.25

var idle_timer: float = 0.0
var last_scroll_value: float = 0.0
var scrollbar_tween: Tween

@onready var v_scrollbar: VScrollBar = get_v_scroll_bar()


func _ready() -> void:
	v_scrollbar.modulate.a = 1.0
	last_scroll_value = scroll_vertical

	scroll_started()


func _process(delta: float) -> void:
	if scroll_vertical != last_scroll_value:
		last_scroll_value = scroll_vertical
		scroll_started()
		return

	idle_timer += delta

	if idle_timer >= hide_delay:
		fade_scrollbar(false)


func scroll_started() -> void:
	idle_timer = 0.0
	fade_scrollbar(true)


func fade_scrollbar(should_show: bool) -> void:
	if scrollbar_tween and scrollbar_tween.is_running():
		scrollbar_tween.kill()

	scrollbar_tween = create_tween()

	scrollbar_tween.tween_property(
		v_scrollbar,
		"modulate:a",
		1.0 if should_show else 0.0,
		fade_duration
	)
