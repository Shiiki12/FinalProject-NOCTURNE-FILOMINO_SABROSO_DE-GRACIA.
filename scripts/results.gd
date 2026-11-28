extends Control


# TYPING SETTINGS (tune these)
const CHAR_TIME: float = 0.03      # seconds per character
const LABEL_GAP: float = 0.12      # pause between labels
const RANK_DELAY: float = 0.35     # extra pause before the rank types
const READ_TIME: float = 2.5       # how long results stay after typing ends
const SKIP_READ_TIME: float = 2.0  # how long results stay after a skip

var can_continue: bool = true

var type_labels: Array = []
var rank_label: Label
var type_tween: Tween
var is_typing: bool = false
var skip_requested: bool = false


func _ready() -> void:
	AudioManager.resume_menu_bgm()

	var song_data: Dictionary = GameData.SONGS.get(
		GameData.result_song_id,
		{}
	)

	var song_title: String = str(
		song_data.get("title", GameData.result_song_id)
	)

	$DarkOverlay/CenterContainer/MainLayout/SongTitle.text = song_title

	var difficulty_label: Label = $DarkOverlay/CenterContainer/MainLayout/DifficultyLabel
	difficulty_label.text = "DIFFICULTY: " + GameData.result_difficulty

	match GameData.result_difficulty.to_upper():
		"EASY":
			difficulty_label.add_theme_color_override(
				"font_color", Color("#00D96B")
			)
		"NORMAL":
			difficulty_label.add_theme_color_override(
				"font_color", Color("#FFD60A")
			)
		"HARD":
			difficulty_label.add_theme_color_override(
				"font_color", Color("#FF0000")
			)
		_:
			difficulty_label.add_theme_color_override(
				"font_color", Color("#FFFFFF")
			)

	$DarkOverlay/CenterContainer/MainLayout/ScoreLabel.text = (
		"SCORE: " + str(GameData.result_score)
	)

	$DarkOverlay/CenterContainer/MainLayout/AccuracyLabel.text = (
		"ACCURACY: %.2f%%" % GameData.result_accuracy
	)

	$DarkOverlay/CenterContainer/MainLayout/MaxComboLabel.text = (
		"MAX COMBO: " + str(GameData.result_max_combo)
	)

	$DarkOverlay/CenterContainer/MainLayout/JudgmentBreakdown/PerfectLabel.text = (
		"PERFECT: " + str(GameData.result_perfect_count)
	)

	$DarkOverlay/CenterContainer/MainLayout/JudgmentBreakdown/GreatLabel.text = (
		"GREAT: " + str(GameData.result_great_count)
	)

	$DarkOverlay/CenterContainer/MainLayout/JudgmentBreakdown/GoodLabel.text = (
		"GOOD: " + str(GameData.result_good_count)
	)

	$DarkOverlay/CenterContainer/MainLayout/JudgmentBreakdown/MissLabel.text = (
		"MISS: " + str(GameData.result_miss_count)
	)

	update_rank(GameData.result_accuracy)

	# Start the typing effect after all the text is filled in
	setup_typing()


func update_rank(accuracy: float) -> void:
	var rank_node: Label = $DarkOverlay/CenterContainer/MainLayout/RankLabel

	if accuracy >= 95.0:
		rank_node.text = "RANK: S"
		rank_node.add_theme_color_override(
			"font_color", Color("#FFD60A")
		)
	elif accuracy >= 85.0:
		rank_node.text = "RANK: A"
		rank_node.add_theme_color_override(
			"font_color", Color("#FFFFFF")
		)
	elif accuracy >= 70.0:
		rank_node.text = "RANK: B"
		rank_node.add_theme_color_override(
			"font_color", Color("#00D9FF")
		)
	else:
		rank_node.text = "RANK: C"
		rank_node.add_theme_color_override(
			"font_color", Color("#FF0000")
		)


# TYPING EFFECT

func setup_typing() -> void:
	var layout: Node = $DarkOverlay/CenterContainer/MainLayout
	var judgments: Node = layout.get_node("JudgmentBreakdown")

	rank_label = layout.get_node("RankLabel")

	# Order here = order they type in
	type_labels = [
		layout.get_node("SongTitle"),
		layout.get_node("DifficultyLabel"),
		rank_label,
		layout.get_node("ScoreLabel"),
		layout.get_node("AccuracyLabel"),
		layout.get_node("MaxComboLabel"),
		judgments.get_node("PerfectLabel"),
		judgments.get_node("GreatLabel"),
		judgments.get_node("GoodLabel"),
		judgments.get_node("MissLabel"),
	]

	for label: Label in type_labels:
		label.visible_characters = 0

	play_typing_sequence()


func play_typing_sequence() -> void:
	is_typing = true
	skip_requested = false

	await get_tree().create_timer(0.3).timeout

	for label: Label in type_labels:
		if skip_requested:
			return

		if label == rank_label:
			await get_tree().create_timer(RANK_DELAY).timeout
			if skip_requested:
				return

		var length: int = label.text.length()

		SoundManager.play("menu_select", -25.0)

		type_tween = create_tween()
		type_tween.tween_property(
			label,
			"visible_characters",
			length,
			length * CHAR_TIME
		)
		await type_tween.finished

		if skip_requested:
			return

		if label == rank_label:
			pop_rank()

		await get_tree().create_timer(LABEL_GAP).timeout

	is_typing = false

	# Let the player read the results, then go to Rewards automatically
	await get_tree().create_timer(READ_TIME).timeout

	if skip_requested or not is_inside_tree():
		return

	continue_to_rewards()


func pop_rank() -> void:
	rank_label.pivot_offset = rank_label.size / 2.0
	rank_label.scale = Vector2(1.4, 1.4)

	var pop := create_tween()
	pop.set_trans(Tween.TRANS_BACK)
	pop.set_ease(Tween.EASE_OUT)
	pop.tween_property(rank_label, "scale", Vector2.ONE, 0.3)


func skip_typing() -> void:
	skip_requested = true

	if type_tween and type_tween.is_valid():
		type_tween.kill()

	for label: Label in type_labels:
		label.visible_characters = -1

	rank_label.scale = Vector2.ONE
	is_typing = false

	# Show the full results for a moment, then go to Rewards
	await get_tree().create_timer(SKIP_READ_TIME).timeout

	if not is_inside_tree():
		return

	continue_to_rewards()


func _input(event: InputEvent) -> void:
	# Taps only skip the typing. They never change the scene.
	if not is_typing:
		return

	var pressed: bool = false

	if event is InputEventMouseButton:
		pressed = event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	elif event is InputEventScreenTouch:
		pressed = event.pressed

	if pressed:
		skip_typing()


func continue_to_rewards() -> void:
	if not can_continue:
		return

	can_continue = false

	TransitionManager.change_scene_with_transition(
		"res://scenes/rewards.tscn"
	)
