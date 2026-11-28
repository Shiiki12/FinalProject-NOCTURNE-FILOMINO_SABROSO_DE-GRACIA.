extends Area2D

signal missed
signal completed

@export var lane_name: String = ""
@export var fall_speed: float = 200.0
var is_being_held: bool = false
var hold_completed: bool = false
@export var hold_duration: float = 1.5
@export var pixels_per_second: float = 200.0

@onready var hold_body: ColorRect = $HoldBody
@onready var hold_loop_player: AudioStreamPlayer2D = $HoldLoopPlayer
var hold_duration_start: float
var original_body_size: Vector2
var hold_glow: ColorRect
var glow_tween: Tween

signal hold_tick
@export var tick_interval: float = 0.1
var tick_timer: float = 0.0

func _ready() -> void:
	add_to_group("hold_notes")
	add_to_group("notes")

	# Save the original duration.
	hold_duration_start = hold_duration

	# Set the hold bar's length based on its duration.
	hold_body.size.y = hold_duration * pixels_per_second

	# Save the new size before the bar starts shrinking.
	original_body_size = hold_body.size

	# Create a glow behind the hold body.
	hold_glow = ColorRect.new()
	hold_glow.name = "HoldGlow"
	hold_glow.color = Color("#FFFFFF")
	hold_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold_glow.position = hold_body.position - Vector2(2, 2)
	hold_glow.size = hold_body.size + Vector2(4, 4)
	hold_glow.modulate.a = 0.0
	hold_glow.z_index = 1

	hold_body.get_parent().add_child(hold_glow)
	hold_body.get_parent().move_child(hold_glow, 0)




func _process(delta: float) -> void:
	# Move toward the hit line.
	if not is_being_held:
		position.y += fall_speed * delta

	# Calculate the bottom of the hold note.
	var hold_bottom = position.y + original_body_size.y

	# Stop at the hit line.
	if not is_being_held and hold_bottom >= 570.0:
		position.y = 570.0 - original_body_size.y

	# Shrink the note if it reaches the hit line without being held.
	if not is_being_held and hold_bottom >= 570.0:
		hold_duration -= delta

		var progress = clampf(
			1.0 - (hold_duration / hold_duration_start),
			0.0,
			1.0
		)

		hold_body.size.y = original_body_size.y * (1.0 - progress)
		hold_body.position.y = original_body_size.y - hold_body.size.y

		if hold_duration <= 0.0:
			missed.emit()
			queue_free()
			return

	# Shrink the note and award combo ticks while holding.
	if is_being_held and not hold_completed:
		hold_duration -= delta
		tick_timer += delta

		# Emit one combo tick every 0.1 seconds.
		while tick_timer >= tick_interval:
			tick_timer -= tick_interval
			hold_tick.emit()

		var progress = clampf(
			1.0 - (hold_duration / hold_duration_start),
			0.0,
			1.0
		)

		hold_body.size.y = original_body_size.y * (1.0 - progress)
		hold_body.position.y = original_body_size.y - hold_body.size.y

		# Finish the hold when its duration reaches zero.
		if hold_duration <= 0.0:
			hold_duration = 0.0
			hold_completed = true
			
			hold_loop_player.stop()
			
			completed.emit()
			queue_free()
			return

	# Keep the glow aligned with the shrinking note.
	if is_instance_valid(hold_glow):
		hold_glow.position = hold_body.position - Vector2(2, 2)
		hold_glow.size = hold_body.size + Vector2(4, 4)





func start_hold() -> void:
	if not hold_completed:
		is_being_held = true
		show_hold_glow()
		if not hold_loop_player.playing:
			hold_loop_player.play()

func stop_hold() -> void:
	if not hold_completed:
		is_being_held = false
		hold_loop_player.stop()

		if glow_tween and glow_tween.is_running():
			glow_tween.kill()

		hold_glow.modulate.a = 0.0

		missed.emit()
		queue_free()


	
func get_press_judgment() -> String:
	var progress = 1.0 - (hold_duration / hold_duration_start)
	progress = clampf(progress, 0.0, 1.0)

	if progress <= 0.10:
		return "PERFECT"
	elif progress <= 0.40:
		return "GREAT"
	elif progress <= 0.75:
		return "GOOD"
	else:
		return "MISS"

func show_hold_glow() -> void:
	if glow_tween and glow_tween.is_running():
		glow_tween.kill()

	hold_glow.modulate.a = 0.1

	glow_tween = create_tween()
	glow_tween.set_loops()

	glow_tween.tween_property(
		hold_glow,
		"modulate:a",
		0.25,
		0.3
	)

	glow_tween.tween_property(
		hold_glow,
		"modulate:a",
		0.1,
		0.3
	)
