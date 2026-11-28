
extends Area2D

signal missed

@export var lane_name: String = ""
@export var fall_speed: float = 200.0

# Visual size controls
@export var note_height: float = 128.0
@export_range(1.0, 1.5, 0.05) var note_width_scale: float = 1.25

const SPAWN_Y: float = 40.0
const HIT_LINE_Y: float = 560.0
const LANE_BOTTOM_Y: float = 720.0
const EDGE_GAP: float = 0.0

const LANE_TOP_LEFT := {
	"Lane1": 460.0,
	"Lane2": 550.0,
	"Lane3": 640.0,
	"Lane4": 730.0
}

const LANE_TOP_RIGHT := {
	"Lane1": 550.0,
	"Lane2": 640.0,
	"Lane3": 730.0,
	"Lane4": 820.0
}

const LANE_BOTTOM_LEFT := {
	"Lane1": 229.0,
	"Lane2": 435.0,
	"Lane3": 640.0,
	"Lane4": 845.0
}

const LANE_BOTTOM_RIGHT := {
	"Lane1": 435.0,
	"Lane2": 640.0,
	"Lane3": 845.0,
	"Lane4": 1051.0
}

const TOP_X := {
	"Lane1": 505.0,
	"Lane2": 595.0,
	"Lane3": 685.0,
	"Lane4": 775.0
}

const BOTTOM_X := {
	"Lane1": 332.0,
	"Lane2": 537.5,
	"Lane3": 742.5,
	"Lane4": 948.0
}

var hit_time: float = 0.0
var song_clock: Node = null
var clock_position_method: String = "get_song_position"
var clock_assigned: bool = false
var has_been_hit: bool = false

@onready var note_texture_rect: TextureRect = $TextureRect
@onready var perspective_body: Polygon2D = $PerspectiveBody


func _ready() -> void:
	add_to_group("notes")

	if note_texture_rect.texture == null:
		push_error("TapNote: Assign a texture to TextureRect.")
		perspective_body.visible = false
		return

	perspective_body.texture = note_texture_rect.texture
	perspective_body.visible = true
	perspective_body.color = Color.WHITE
	perspective_body.modulate = Color.WHITE
	perspective_body.z_index = 10

	# Hide the original rectangular texture.
	note_texture_rect.visible = false

	_update_perspective_body()


func _process(_delta: float) -> void:
	if has_been_hit:
		return

	if not clock_assigned or not is_instance_valid(song_clock):
		return

	var current_song_time: float = song_clock.get_song_position()

	# Keep the note synchronized with the music.
	position.y = HIT_LINE_Y - (
		(hit_time - current_song_time) * fall_speed
	)

	# Move horizontally with the lane perspective.
	var progress: float = clampf(
		(position.y - SPAWN_Y) / (LANE_BOTTOM_Y - SPAWN_Y),
		0.0,
		1.0
	)

	if TOP_X.has(lane_name) and BOTTOM_X.has(lane_name):
		position.x = lerpf(
			TOP_X[lane_name],
			BOTTOM_X[lane_name],
			progress
		)

	_update_perspective_body()

	# Preserve the original miss timing.
	if current_song_time > hit_time + 0.25:
		missed.emit()
		queue_free()


func _update_perspective_body() -> void:
	if not is_instance_valid(perspective_body):
		return

	if not LANE_TOP_LEFT.has(lane_name):
		perspective_body.visible = false
		return

	var texture: Texture2D = perspective_body.texture

	if texture == null:
		perspective_body.visible = false
		return

	# Keep the original note height.
	var body_top: float = position.y - note_height / 2.0
	var body_bottom: float = position.y + note_height / 2.0

	# Clip the note above the lane entrance.
	var clipped_top: float = maxf(body_top, SPAWN_Y)

	if body_bottom <= clipped_top or body_top > LANE_BOTTOM_Y:
		perspective_body.visible = false
		return

	perspective_body.visible = true

	var top_progress: float = clampf(
		(clipped_top - SPAWN_Y) / (LANE_BOTTOM_Y - SPAWN_Y),
		0.0,
		1.0
	)

	var bottom_progress: float = clampf(
		(body_bottom - SPAWN_Y) / (LANE_BOTTOM_Y - SPAWN_Y),
		0.0,
		1.0
	)

	# Calculate the lane boundaries at the note's top.
	var left_top: float = lerpf(
		LANE_TOP_LEFT[lane_name],
		LANE_BOTTOM_LEFT[lane_name],
		top_progress
	) + EDGE_GAP

	var right_top: float = lerpf(
		LANE_TOP_RIGHT[lane_name],
		LANE_BOTTOM_RIGHT[lane_name],
		top_progress
	) - EDGE_GAP

	# Calculate the lane boundaries at the note's bottom.
	var left_bottom: float = lerpf(
		LANE_TOP_LEFT[lane_name],
		LANE_BOTTOM_LEFT[lane_name],
		bottom_progress
	) + EDGE_GAP

	var right_bottom: float = lerpf(
		LANE_TOP_RIGHT[lane_name],
		LANE_BOTTOM_RIGHT[lane_name],
		bottom_progress
	) - EDGE_GAP

	# Expand the visual width around the center of each edge.
	# A scale of 1.25 means 25% wider than the lane width.
	var top_center: float = (left_top + right_top) / 2.0
	var top_half_width: float = (
		(right_top - left_top) / 2.0
	) * note_width_scale

	left_top = top_center - top_half_width
	right_top = top_center + top_half_width

	var bottom_center: float = (left_bottom + right_bottom) / 2.0
	var bottom_half_width: float = (
		(right_bottom - left_bottom) / 2.0
	) * note_width_scale

	left_bottom = bottom_center - bottom_half_width
	right_bottom = bottom_center + bottom_half_width

	# Convert screen coordinates to Polygon2D-local coordinates.
	var local_top_y: float = clipped_top - position.y
	var local_bottom_y: float = body_bottom - position.y

	perspective_body.polygon = PackedVector2Array([
		Vector2(left_top - position.x, local_top_y),
		Vector2(right_top - position.x, local_top_y),
		Vector2(right_bottom - position.x, local_bottom_y),
		Vector2(left_bottom - position.x, local_bottom_y)
	])

	# Preserve the texture and clip its upper portion if necessary.
	var texture_width: float = float(texture.get_width())
	var texture_height: float = float(texture.get_height())

	var body_height: float = body_bottom - body_top
	var top_fraction: float = 0.0

	if body_height > 0.0:
		top_fraction = clampf(
			(clipped_top - body_top) / body_height,
			0.0,
			1.0
		)

	perspective_body.uv = PackedVector2Array([
		Vector2(0.0, texture_height * top_fraction),
		Vector2(texture_width, texture_height * top_fraction),
		Vector2(texture_width, texture_height),
		Vector2(0.0, texture_height)
	])


func hit(show_effect: bool = true) -> void:
	if has_been_hit:
		return

	has_been_hit = true

	# Only create the visual effect if enabled.
	if show_effect:
		var hit_effect = preload(
			"res://scenes/Effects/HitEffect.tscn"
		).instantiate()

		get_parent().add_child(hit_effect)
		hit_effect.global_position = global_position

	# Always remove the note after a successful hit.
	queue_free()
