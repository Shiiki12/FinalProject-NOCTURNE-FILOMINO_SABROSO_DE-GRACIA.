extends Control


# TYPING SETTINGS (tune these)
const CHAR_TIME: float = 0.04      # seconds per character
const LABEL_GAP: float = 0.15      # pause between labels
const ECHO_DELAY: float = 0.25     # extra pause before the Echo amount

var echo_reward: int = 0

var type_labels: Array = []
var rank_label: Label
var echo_label: Label
var menu_button: Button
var type_tween: Tween
var is_typing: bool = false
var skip_requested: bool = false


func _ready() -> void:
	var accuracy: float = GameData.result_accuracy
	var rank: String = get_rank(accuracy)
	var difficulty: String = GameData.selected_difficulty

	echo_reward = get_echo_reward(rank, difficulty)

	$DarkOverlay/CenterContainer/MainLayout/RewardTitle.text = "REWARDS"
	$DarkOverlay/CenterContainer/MainLayout/RankLabel.text = "RANK: " + rank
	$DarkOverlay/CenterContainer/MainLayout/RewardDescription.text = "ECHO EARNED"
	$DarkOverlay/CenterContainer/MainLayout/EchoRewardLabel.text = "+" + str(echo_reward)

	ButtonTween.add_button($DarkOverlay/CenterContainer/MainLayout/MenuButton)

	print("========== REWARD DEBUG ==========")
	print("DIFFICULTY: ", difficulty)
	print("RANK: ", rank)
	print("ECHO BEFORE REWARD: ", GameData.echo)
	print("REWARD TO ADD: ", echo_reward)
	print("REWARD ALREADY CLAIMED: ", GameData.result_reward_claimed)

	if not GameData.result_reward_claimed:
		GameData.echo += echo_reward
		GameData.result_reward_claimed = true
		SaveManager.save_game()

	print("ECHO AFTER REWARD: ", GameData.echo)
	print("=================================")

	# Start the typing effect after all the text is filled in
	setup_typing()


func get_rank(accuracy: float) -> String:
	if accuracy >= 95.0:
		return "S"
	elif accuracy >= 85.0:
		return "A"
	elif accuracy >= 70.0:
		return "B"
	else:
		return "C"


func get_echo_reward(rank: String, difficulty: String) -> int:
	var base_reward: int = 0
	var multiplier: float = 1.0

	match rank:
		"S":
			base_reward = 500
		"A":
			base_reward = 350
		"B":
			base_reward = 200
		"C":
			base_reward = 100

	match difficulty.to_lower():
		"easy":
			multiplier = 1.0
		"normal":
			multiplier = 1.5
		"hard":
			multiplier = 2.0

	return int(base_reward * multiplier)


# TYPING EFFECT

func setup_typing() -> void:
	var layout: Node = $DarkOverlay/CenterContainer/MainLayout

	rank_label = layout.get_node("RankLabel")
	echo_label = layout.get_node("EchoRewardLabel")
	menu_button = layout.get_node("MenuButton")

	# Order here = order they type in
	type_labels = [
		layout.get_node("RewardTitle"),
		rank_label,
		layout.get_node("RewardDescription"),
		echo_label,
	]

	for label: Label in type_labels:
		label.visible_characters = 0

	# Invisible but still taking up space, and not pressable yet
	menu_button.modulate.a = 0.0
	menu_button.disabled = true

	play_typing_sequence()


func play_typing_sequence() -> void:
	is_typing = true
	skip_requested = false

	await get_tree().create_timer(0.3).timeout

	for label: Label in type_labels:
		if skip_requested:
			return

		if label == echo_label:
			await get_tree().create_timer(ECHO_DELAY).timeout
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

		if label == rank_label or label == echo_label:
			pop_label(label)

		await get_tree().create_timer(LABEL_GAP).timeout

	is_typing = false

	await get_tree().create_timer(0.3).timeout

	if skip_requested:
		return

	show_menu_button()


func pop_label(label: Label) -> void:
	label.pivot_offset = label.size / 2.0
	label.scale = Vector2(1.4, 1.4)

	var pop := create_tween()
	pop.set_trans(Tween.TRANS_BACK)
	pop.set_ease(Tween.EASE_OUT)
	pop.tween_property(label, "scale", Vector2.ONE, 0.3)


func show_menu_button() -> void:
	menu_button.disabled = false

	var fade := create_tween()
	fade.tween_property(menu_button, "modulate:a", 1.0, 0.4)


func skip_typing() -> void:
	skip_requested = true

	if type_tween and type_tween.is_valid():
		type_tween.kill()

	for label: Label in type_labels:
		label.visible_characters = -1
		label.scale = Vector2.ONE

	is_typing = false
	show_menu_button()


func _input(event: InputEvent) -> void:
	# Taps only skip the typing. They never leave the scene.
	if not is_typing:
		return

	var pressed: bool = false

	if event is InputEventMouseButton:
		pressed = event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	elif event is InputEventScreenTouch:
		pressed = event.pressed

	if pressed:
		skip_typing()


func _on_menu_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)

	TransitionManager.change_scene_with_transition(
		"res://scenes/HubMenu.tscn"
	)
