extends CanvasLayer

@onready var slash: AnimatedSprite2D = $SlashAnimation

func _ready() -> void:
	layer = 100
	slash.visible = false


func change_scene_with_transition(scene_path: String) -> void:
	slash.visible = true
	slash.frame = 0
	slash.play("slash_transition")
	SoundManager.play("transitionsound", -23.0)

	# Wait until the slash reaches frame 10.
	while slash.frame < 10:
		await slash.frame_changed

	# Switch scenes while the slash is covering the screen.
	var error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Failed to change scene: " + scene_path)
		slash.stop()
		slash.visible = false
		return

	# Let the remaining frames play over Song Select.
	await slash.animation_finished
	slash.visible = false
