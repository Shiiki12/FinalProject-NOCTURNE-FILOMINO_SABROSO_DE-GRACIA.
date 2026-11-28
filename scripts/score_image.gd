
extends TextureRect

@export var score_grow_threshold: int = 100000
@export var grown_width: float = 460.0
@export var animation_duration: float = 0.2

@onready var score_gauge: TextureProgressBar = $ScoreGauge

var original_size: Vector2
var original_scale: Vector2 = Vector2.ONE
var gauge_original_scale: Vector2
var is_grown: bool = false
var resize_tween: Tween
var pop_tween: Tween


func _ready() -> void:
	original_size = size
	original_scale = scale
	gauge_original_scale = score_gauge.scale

	# Center the pop animation around the panel's center.
	pivot_offset = size / 2.0


func update_score(score: int) -> void:
	var should_grow: bool = score >= score_grow_threshold

	if should_grow != is_grown:
		is_grown = should_grow

		if resize_tween and resize_tween.is_running():
			resize_tween.kill()

		var target_width: float = original_size.x
		var target_gauge_scale_x: float = gauge_original_scale.x

		if is_grown:
			target_width = grown_width
			target_gauge_scale_x = 0.42
		else:
			target_gauge_scale_x = 0.38

		resize_tween = create_tween()

		resize_tween.tween_property(
			self,
			"size:x",
			target_width,
			animation_duration
		).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		resize_tween.parallel().tween_property(
			score_gauge,
			"scale:x",
			target_gauge_scale_x,
			animation_duration
		).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Pop whenever points are gained.
	if pop_tween and pop_tween.is_running():
		pop_tween.kill()

	pop_tween = create_tween()
	pop_tween.tween_property(
		self,
		"scale",
		original_scale * 1.05,
		0.08
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	pop_tween.tween_property(
		self,
		"scale",
		original_scale,
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
