extends Area2D

signal missed
signal completed
signal hold_tick

@export var lane_name: String = ""
@export var fall_speed: float = 200.0
@export var hold_duration: float = 1.5
@export var pixels_per_second: float = 200.0
@export var tick_interval: float = 0.1

var is_being_held: bool = false
var hold_completed: bool = false
var hold_started: bool = false

var hit_time: float = 0.0
var song_clock: Node = null
var clock_assigned: bool = false

var release_count: int = 0

var hold_judgment: String = "PERFECT"
var judgment_assigned: bool = false

var hold_duration_start: float
var original_body_size: Vector2
var original_body_position: Vector2
var tick_timer: float = 0.0

var hold_end_time: float = 0.0
var last_tick_song_time: float = 0.0

var glow_tween: Tween

@onready var hold_body: TextureRect = $Hold_Body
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




func _process(delta: float) -> void:
	if not is_instance_valid(hold_body):
		return

	if not clock_assigned or not is_instance_valid(song_clock):
		return

	var current_song_time: float = song_clock.get_song_position()

	# Move the hold note toward the hit line using song time.
	var time_until_hit: float = maxf(
		hit_time - current_song_time,
		0.0
	)

	position.y = (
		570.0
		- (time_until_hit * fall_speed)
		- original_body_size.y
	)

# Keep the hold available until its actual end time.
	if not hold_started:
		hold_duration = clampf(hold_end_time - current_song_time, 0.0, hold_duration_start)
		_update_hold_bar()
		if current_song_time >= hold_end_time:
			missed.emit()
			queue_free()
		return

	if hold_completed:
		return

	# Calculate remaining duration from the song clock.
	hold_duration = clampf(
		hold_end_time - current_song_time,
		0.0,
		hold_duration_start
	)

	_update_hold_bar()

# Award ticks only while the key is held and the charted
# hold duration is active.
	if is_being_held and current_song_time >= hit_time and current_song_time < hold_end_time:
		tick_timer += delta

		while tick_timer >= tick_interval:
			tick_timer -= tick_interval
			hold_tick.emit()
	else:
		# Don't accumulate ticks before the hold starts,
		# after it ends, or while the key is released.
		tick_timer = 0.0


	# Complete or miss when the charted hold duration ends.
	if current_song_time >= hold_end_time:
		hold_duration = 0.0
		_update_hold_bar()

		if is_being_held:
			if release_count >= 2:
				if hold_judgment == "PERFECT" or hold_judgment == "GREAT":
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



func _update_hold_bar() -> void:
	var remaining: float = clampf(hold_duration / hold_duration_start, 0.0, 1.0)

	hold_body.size.y = original_body_size.y * remaining
	hold_body.position.y = original_body_position.y + original_body_size.y * (1.0 - remaining)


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
		1.0 - (hold_duration / hold_duration_start), 0.0, 1.0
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

	# Downgrade the final judgment after recovering from releases.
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

	# Brighten the bar to a hot gold-white, then pulse while the key is held.
	glow_tween = create_tween().set_loops()
	glow_tween.tween_property(hold_body, "self_modulate", Color(1.8, 1.6, 0.9), 0.25)
	glow_tween.tween_property(hold_body, "self_modulate", Color(1.2, 1.0, 0.5), 0.25)


func hide_hold_glow() -> void:
	if glow_tween and glow_tween.is_running():
		glow_tween.kill()

	hold_body.self_modulate = Color.WHITE
