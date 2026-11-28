
extends Control

@onready var character: TextureRect = $Character
@onready var background: TextureRect = $Background

var character_tween: Tween
var background_tween: Tween

var original_character_modulate: Color
var original_background_modulate: Color
var original_character_scale: Vector2


func _ready() -> void:
	
	# Start menu background music
	AudioManager.play_menu_bgm(
		preload("res://audio/songs/BGM.mp3")
	)
	
	
	
	original_character_modulate = character.modulate
	original_background_modulate = background.modulate
	original_character_scale = character.scale

	var play_button: Button = $MarginContainer/VBoxContainer/PlayHolder/PlayButton
	var settings_button: Button = $MarginContainer/VBoxContainer/SettingsHolder/SettingsButton
	var quit_button: Button = $MarginContainer/VBoxContainer/QuitHolder/QuitButton

	setup_button(
		play_button,
		$MarginContainer/VBoxContainer/PlayHolder/PlayButtonShadow,
		$MarginContainer/VBoxContainer/PlayHolder/PlayButtonRed
	)

	setup_button(
		settings_button,
		$MarginContainer/VBoxContainer/SettingsHolder/SettingsButtonShadow,
		$MarginContainer/VBoxContainer/SettingsHolder/SettingsButtonRed
	)

	setup_button(
		quit_button,
		$MarginContainer/VBoxContainer/QuitHolder/QuitButtonShadow,
		$MarginContainer/VBoxContainer/QuitHolder/QuitButtonRed
	)

	if not play_button.pressed.is_connected(_on_play_button_pressed):
		play_button.pressed.connect(_on_play_button_pressed)

	if not settings_button.pressed.is_connected(_on_settings_button_pressed):
		settings_button.pressed.connect(_on_settings_button_pressed)

	if not quit_button.pressed.is_connected(_on_quit_button_pressed):
		quit_button.pressed.connect(_on_quit_button_pressed)


func setup_button(
	button: Button,
	shadow: Control,
	red_effect: Control
) -> void:

	ButtonTween.add_button(
		button,
		[button, shadow, red_effect]
	)

	if not button.mouse_entered.is_connected(_on_menu_move):
		button.mouse_entered.connect(_on_menu_move)

	if not button.mouse_entered.is_connected(activate_hover_effects):
		button.mouse_entered.connect(activate_hover_effects)

	if not button.mouse_entered.is_connected(darken_background):
		button.mouse_entered.connect(darken_background)

	if not button.mouse_exited.is_connected(reset_hover_effects):
		button.mouse_exited.connect(reset_hover_effects)

	if not button.mouse_exited.is_connected(reset_background):
		button.mouse_exited.connect(reset_background)

	# Reset effects when pressed, including on touchscreen.
	if not button.pressed.is_connected(reset_hover_effects):
		button.pressed.connect(reset_hover_effects)


func _on_menu_move() -> void:
	SoundManager.play("menu_move", -15.0)


func activate_hover_effects() -> void:
	if character_tween and character_tween.is_running():
		character_tween.kill()

	character_tween = create_tween()
	character_tween.set_parallel(true)

	character_tween.tween_property(
		character,
		"scale",
		original_character_scale * 1.04,
		0.2
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	character_tween.tween_property(
		character,
		"modulate",
		Color.WHITE,
		0.2
	)


func reset_character() -> void:
	if character_tween and character_tween.is_running():
		character_tween.kill()

	character_tween = create_tween()
	character_tween.set_parallel(true)

	character_tween.tween_property(
		character,
		"scale",
		original_character_scale,
		0.2
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	character_tween.tween_property(
		character,
		"modulate",
		original_character_modulate,
		0.2
	)


func darken_background() -> void:
	if background_tween and background_tween.is_running():
		background_tween.kill()

	background_tween = create_tween()
	background_tween.tween_property(
		background,
		"modulate",
		Color(0.115, 0.115, 0.115, 1.0),
		0.2
	)


func reset_background() -> void:
	if background_tween and background_tween.is_running():
		background_tween.kill()

	background_tween = create_tween()
	background_tween.tween_property(
		background,
		"modulate",
		original_background_modulate,
		0.2
	)


func reset_hover_effects() -> void:
	reset_character()
	reset_background()


func _on_play_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)

	if not SaveManager.tutorial_completed:
		GameData.tutorial_mode = true

		TransitionManager.change_scene_with_transition(
			"res://scenes/gameplay.tscn"
		)
	else:
		GameData.tutorial_mode = false

		TransitionManager.change_scene_with_transition(
			"res://scenes/HubMenu.tscn"
		)


func _on_settings_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	GameData.previous_scene_path = get_tree().current_scene.scene_file_path
	TransitionManager.change_scene_with_transition(
		"res://scenes/Settings.tscn"
	)


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func play_transition() -> void:
	$SlashAnimation.visible = true
	$SlashAnimation.play("slash_transition")
