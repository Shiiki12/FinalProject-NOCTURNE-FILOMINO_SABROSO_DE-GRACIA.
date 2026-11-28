
extends Area2D

signal missed
signal completed
signal hold_tick

@export var lane_name: String = ""
@export var fall_speed: float = 200.0
@export var hold_duration: float = 1.5
@export var pixels_per_second: float = 200.0
@export var tick_interval: float = 0.1

const SPAWN_Y: float = 40.0
const HIT_LINE_Y: float = 550
const EDGE_GAP: float = 5.0

# Updated NOCTURNE lane boundaries.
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
	"Lane1": 280.0,
	"Lane2": 460.0,
	"Lane3": 640.0,
	"Lane4": 820.0
}

const LANE_BOTTOM_RIGHT := {
	"Lane1": 460.0,
	"Lane2": 640.0,
	"Lane3": 820.0,
	"Lane4": 1000.0
}

# Horizontal movement follows each lane's center.
const TOP_X := {
	"Lane1": 505.0,
	"Lane2": 595.0,
	"Lane3": 685.0,
	"Lane4": 775.0
}

const BOTTOM_X := {
	"Lane1": 370.0,
	"Lane2": 550.0,
	"Lane3": 730.0,
	"Lane4": 910.0
}

var is_being_held: bool = false
var hold_completed: bool = false
var hold_started: bool = false

var hit_time: float = 0.0
var song_clock: Node = null
var clock_assigned: bool = false

var release_count: int = 0
var hold_judgment: String = "PERFECT"
var judgment_assigned: bool = false

var hold_duration_start: float = 1.5
var original_body_size: Vector2 = Vector2.ZERO
var original_body_position: Vector2 = Vector2.ZERO
var tick_timer: float = 0.0

var hold_end_time: float = 0.0
var last_tick_song_time: float = 0.0

var glow_tween: Tween

@onready var hold_body: TextureRect = $Hold_Body
@onready var perspective_body: Polygon2D = $PerspectiveBody
@onready var hold_loop_player: AudioStreamPlayer2D = $HoldLoopPlayer


func _ready() -> void:
	add_to_group("hold_notes")
	add_to_group("notes")

	hold_duration = maxf(hold_duration, 0.01)
	hold_duration_start = hold_duration
	tick_interval = maxf(tick_interval, 0.01)

	hold_end_time = hit_time + hold_duration_start
	last_tick_song_time = hit_time

	if hold_body.texture == null:
		push_error("HoldNote: Assign a texture to Hold_Body.")
		return

	original_body_position = hold_body.position

	hold_body.size.y = hold_duration * pixels_per_second
	original_body_size = hold_body.size

	hold_body.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hold_body.stretch_mode = TextureRect.STRETCH_SCALE

	# Draw the hold texture through the perspective polygon.
	perspective_body.texture = hold_body.texture
	perspective_body.visible = true
	perspective_body.color = Color.WHITE
	perspective_body.modulate = Color.WHITE

	# Hide the rectangular source.
	hold_body.visible = false

	if clock_assigned and is_instance_valid(song_clock):
		_update_note_position()

	_update_hold_bar()
	_update_perspective_body()


func _process(delta: float) -> void:
	if not is_instance_valid(hold_body):
		return

	if not clock_assigned or not is_instance_valid(song_clock):
		return

	var current_song_time: float = song_clock.get_song_position()

	_update_note_position()

	if not hold_started:
		hold_duration = clampf(
			hold_end_time - current_song_time,
			0.0,
			hold_duration_start
		)

		_update_hold_bar()
		_update_perspective_body()

		if current_song_time >= hold_end_time:
			missed.emit()
			queue_free()

		return

	if hold_completed:
		return

	hold_duration = clampf(
		hold_end_time - current_song_time,
		0.0,
		hold_duration_start
	)

	_update_hold_bar()
	_update_perspective_body()

	# Preserve hold ticks.
	if (
		is_being_held
		and current_song_time >= hit_time
		and current_song_time < hold_end_time
	):
		tick_timer += delta

		while tick_timer >= tick_interval:
			tick_timer -= tick_interval
			hold_tick.emit()
	else:
		tick_timer = 0.0

	if current_song_time >= hold_end_time:
		hold_duration = 0.0
		_update_hold_bar()
		_update_perspective_body()

		if is_being_held:
			if release_count >= 2:
				if (
					hold_judgment == "PERFECT"
					or hold_judgment == "GREAT"
				):
					hold_judgment = "GOOD"
			elif release_count == 1:
				if hold_judgment == "PERFECT":
					hold_judgment = "GREAT"

			hold_completed = true
			hold_loop_player.stop()
			hide_hold_glow()
			completed.emit()
		else:
			missed.emit()

		queue_free()


func _update_note_position() -> void:
	var current_song_time: float = song_clock.get_song_position()

	var time_until_hit: float = maxf(
		hit_time - current_song_time,
		0.0
	)

	position.y = (
		HIT_LINE_Y
		- (time_until_hit * fall_speed)
		- original_body_size.y
	)

	var head_y: float = HIT_LINE_Y - (
		time_until_hit * fall_speed
	)

	var progress: float = clampf(
		(head_y - SPAWN_Y) / (HIT_LINE_Y - SPAWN_Y),
		0.0,
		1.0
	)

	if TOP_X.has(lane_name) and BOTTOM_X.has(lane_name):
		position.x = lerpf(
			TOP_X[lane_name],
			BOTTOM_X[lane_name],
			progress
		)


func _update_hold_bar() -> void:
	var remaining: float = clampf(
		hold_duration / hold_duration_start,
		0.0,
		1.0
	)

	# Keep the remaining body anchored to its bottom.
	hold_body.size.y = original_body_size.y * remaining

	hold_body.position.y = (
		original_body_position.y
		+ original_body_size.y * (1.0 - remaining)
	)


func _update_perspective_body() -> void:
	if not is_instance_valid(perspective_body):
		return

	if not LANE_TOP_LEFT.has(lane_name):
		perspective_body.visible = false
		return

	var texture: Texture2D = hold_body.texture

	if texture == null:
		perspective_body.visible = false
		return

	# Body boundaries in gameplay coordinates.
	var body_top: float = position.y + hold_body.position.y
	var body_bottom: float = body_top + hold_body.size.y

	# Clip the body above the lane entrance.
	var clipped_top: float = maxf(body_top, SPAWN_Y)

	if body_bottom <= clipped_top:
		perspective_body.visible = false
		return

	perspective_body.visible = true

	# Calculate perspective progress at the top and bottom.
	var top_progress: float = clampf(
		(clipped_top - SPAWN_Y) / (HIT_LINE_Y - SPAWN_Y),
		0.0,
		1.0
	)

	var bottom_progress: float = clampf(
		(body_bottom - SPAWN_Y) / (HIT_LINE_Y - SPAWN_Y),
		0.0,
		1.0
	)

	# Interpolate lane edges at each height.
	var left_top: float = lerpf(
		LANE_TOP_LEFT[lane_name],
		LANE_BOTTOM_LEFT[lane_name],
		top_progress
	)

	var right_top: float = lerpf(
		LANE_TOP_RIGHT[lane_name],
		LANE_BOTTOM_RIGHT[lane_name],
		top_progress
	)

	var left_bottom: float = lerpf(
		LANE_TOP_LEFT[lane_name],
		LANE_BOTTOM_LEFT[lane_name],
		bottom_progress
	)

	var right_bottom: float = lerpf(
		LANE_TOP_RIGHT[lane_name],
		LANE_BOTTOM_RIGHT[lane_name],
		bottom_progress
	)

	# Keep a small gap between the hold body and lane borders.
	left_top += EDGE_GAP
	right_top -= EDGE_GAP
	left_bottom += EDGE_GAP
	right_bottom -= EDGE_GAP

	# Convert screen coordinates to Polygon2D-local coordinates.
	var local_top_y: float = clipped_top - position.y
	var local_bottom_y: float = body_bottom - position.y

	perspective_body.polygon = PackedVector2Array([
		Vector2(left_top - position.x, local_top_y),
		Vector2(right_top - position.x, local_top_y),
		Vector2(right_bottom - position.x, local_bottom_y),
		Vector2(left_bottom - position.x, local_bottom_y)
	])

	# Crop the texture at the clipped top.
	var body_height: float = body_bottom - body_top
	var top_fraction: float = 0.0

	if body_height > 0.0:
		top_fraction = clampf(
			(clipped_top - body_top) / body_height,
			0.0,
			1.0
		)

	var texture_width: float = float(texture.get_width())
	var texture_height: float = float(texture.get_height())

	perspective_body.uv = PackedVector2Array([
		Vector2(0.0, texture_height * top_fraction),
		Vector2(texture_width, texture_height * top_fraction),
		Vector2(texture_width, texture_height),
		Vector2(0.0, texture_height)
	])


func start_hold() -> void:
	if hold_completed or hold_duration <= 0.0:
		return

	if not is_being_held:
		is_being_held = true
		hold_started = true
		show_hold_glow()

		if not hold_loop_player.playing:
			hold_loop_player.play()


func stop_hold() -> void:
	if hold_completed or not is_being_held:
		return

	is_being_held = false
	release_count += 1

	hold_loop_player.stop()
	hide_hold_glow()


func get_press_judgment() -> String:
	var progress: float = clampf(
		1.0 - (hold_duration / hold_duration_start),
		0.0,
		1.0
	)

	var judgment: String

	if progress <= 0.10:
		judgment = "PERFECT"
	elif progress <= 0.40:
		judgment = "GREAT"
	elif progress <= 0.75:
		judgment = "GOOD"
	else:
		judgment = "MISS"

	if release_count >= 2:
		if judgment == "PERFECT" or judgment == "GREAT":
			judgment = "GOOD"
	elif release_count == 1:
		if judgment == "PERFECT":
			judgment = "GREAT"

	return judgment


func show_hold_glow() -> void:
	if glow_tween and glow_tween.is_running():
		glow_tween.kill()

	glow_tween = create_tween().set_loops()

	glow_tween.tween_property(
		perspective_body,
		"modulate",
		Color(1.8, 1.6, 0.9),
		0.25
	)

	glow_tween.tween_property(
		perspective_body,
		"modulate",
		Color(1.2, 1.0, 0.5),
		0.25
	)


func hide_hold_glow() -> void:
	if glow_tween and glow_tween.is_running():
		glow_tween.kill()

	perspective_body.modulate = Color.WHITE
