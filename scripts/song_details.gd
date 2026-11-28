extends Control

var selected_difficulty: String = ""
var menu_was_open: bool = false


func _ready() -> void:
	AudioManager.continue_preview_without_timer()
	
# MOUSE FILTER SETTINGS
	$MenuOverlay.mouse_filter = Control.MOUSE_FILTER_STOP
	$MenuPanel.mouse_filter = Control.MOUSE_FILTER_STOP
	$MenuPanel/PanelBackground.mouse_filter = Control.MOUSE_FILTER_IGNORE

# Hide menu initially.
	$MenuOverlay.hide()
	$MenuPanel.hide()

	$PlayButton.self_modulate = Color(0.5, 0.5, 0.5)

	# Connect difficulty buttons.
	connect_button($MainLayout/EasyButton, _on_easy_button_pressed)
	connect_button($MainLayout/NormalButton, _on_normal_button_pressed)
	connect_button($MainLayout/HardButton, _on_hard_button_pressed)

	# Connect top bar buttons.
	connect_button($TopBar/BackButton, _on_back_button_pressed)
	connect_button($TopBar/MenuButton, _on_menu_button_pressed)

	# Connect Play button.
	connect_button($PlayButton, _on_play_button_pressed)

	# Connect menu buttons.
	connect_button($MenuPanel/VBoxContainer/SettingsButton, _on_settings_button_pressed)
	connect_button($MenuPanel/VBoxContainer/MainMenuButton, _on_main_menu_button_pressed)
	connect_button($MenuPanel/VBoxContainer/RecordsButton, _on_records_button_pressed)
	connect_button($MenuPanel/VBoxContainer/CloseButton, _on_close_button_pressed)

	# Button animations.
	ButtonTween.add_button($MainLayout/EasyButton)
	ButtonTween.add_button($MainLayout/NormalButton)
	ButtonTween.add_button($MainLayout/HardButton)
	ButtonTween.add_button($PlayButton)
	ButtonTween.add_button($TopBar/BackButton)
	ButtonTween.add_button($TopBar/MenuButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/SettingsButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/MainMenuButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/RecordsButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/CloseButton)

	update_song_details()


# Button connections.
func connect_button(button: BaseButton, callback: Callable) -> void:
	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)


# Load selected song from GameData.

func update_song_details() -> void:
	var song_id: String = GameData.selected_song_id

	if not GameData.SONGS.has(song_id):
		push_error("Unknown song ID: " + song_id)
		return

	var song: Dictionary = GameData.SONGS[song_id]

	# Song artwork.
	$MainLayout/PhantomRecordCard/SongCover.texture = song.get("cover") as Texture2D

	# Song information.
	$MainLayout/Content/Upper/SongTitle.text = str(song.get("title", "UNKNOWN SONG"))

	var bpm: String = str(song.get("bpm", "—"))
	var genre: String = str(song.get("genre", "UNKNOWN GENRE"))
	var key: String = str(song.get("key", "—"))

	$MainLayout/Content/Upper/SongDetails.text = "BPM: %s  |  GENRE: %s  |  %s" % [
		bpm,
		genre,
		key
	]

	# Check audio path stored in GameData.
	var audio_path: String = str(song.get("audio", ""))

	if audio_path.is_empty() or not ResourceLoader.exists(audio_path):
		push_error("Song audio not found: " + audio_path)
	else:
		print("Song audio loaded in GameData: ", audio_path)

	print("Song Details loaded: ", song.get("title", "UNKNOWN SONG"))



# Difficulty selection.
func _on_easy_button_pressed() -> void:
	select_difficulty("EASY")


func _on_normal_button_pressed() -> void:
	select_difficulty("NORMAL")


func _on_hard_button_pressed() -> void:
	select_difficulty("HARD")


func select_difficulty(difficulty: String) -> void:
	selected_difficulty = difficulty
	GameData.selected_difficulty = difficulty
	$PlayButton.self_modulate = Color.WHITE

	print("Selected difficulty: ", selected_difficulty)


# Play button.
func _on_play_button_pressed() -> void:
	if selected_difficulty == "":
		SoundManager.play("disabled")
		return

	AudioManager.stop_preview()

	TransitionManager.change_scene_with_transition(
		"res://scenes/gameplay.tscn"
	)

# Back button.
func _on_back_button_pressed() -> void:
	SoundManager.play("back", -10.0)
	TransitionManager.change_scene_with_transition(
		"res://scenes/song_select.tscn"
	)


# Pause menu.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		ButtonTween.animate_press_effect($TopBar/MenuButton)
		toggle_menu()
		get_viewport().set_input_as_handled()


func toggle_menu() -> void:
	var should_open: bool = not $MenuPanel.visible

	$MenuOverlay.visible = should_open
	$MenuPanel.visible = should_open

	if should_open:
		menu_was_open = true
		AudioManager.pause_preview()
	else:
		resume_preview()


func close_menu() -> void:
	$MenuOverlay.hide()
	$MenuPanel.hide()
	resume_preview()


func resume_preview() -> void:
	if menu_was_open:
		menu_was_open = false
		AudioManager.resume_preview()


# Menu buttons.
func _on_menu_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	toggle_menu()


func _on_close_button_pressed() -> void:
	close_menu()


func _on_main_menu_button_pressed() -> void:
	close_menu()
	AudioManager.stop_preview()
	AudioManager.resume_menu_bgm()
	TransitionManager.change_scene_with_transition(
		"res://scenes/main_menu.tscn"
	)


func _on_settings_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	GameData.previous_scene_path = get_tree().current_scene.scene_file_path
	AudioManager.pause_preview()
	AudioManager.resume_menu_bgm()
	TransitionManager.change_scene_with_transition(
		"res://scenes/Settings.tscn"
	)


func _on_records_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	GameData.previous_scene_path = get_tree().current_scene.scene_file_path
	TransitionManager.change_scene_with_transition(
		"res://scenes/records.tscn"
	)
