
extends Control

# Variables
var preview_duration: float = 20.0
var selected_song_id: String = "phantom"
var menu_was_open: bool = false
var selected_card: Control = null
var card_tweens: Dictionary = {}
var song_cards: Dictionary = {}


func _ready() -> void:
	# Connect top bar buttons.
	connect_button($TopBar/BackButton, _on_back_button_pressed)
	connect_button($TopBar/MenuButton, _on_menu_button_pressed)

	# Register song cards.
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/PhantomCard, "phantom")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/MidnightCard, "midnight")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/AscensionCard, "ascension")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/PhantomCircuitCard, "phantom_circuit")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/VelvetHeistCard, "velvet_heist")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/BreakTheFrameCard, "break_the_frame")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/LastTrainCard, "last_train")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/FinalCallCard, "final_curtain_call")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/OverdriveCard, "overdrive")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/ShatteredHaloCard, "shattered_halo")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/StrobeRainCard, "strobe_rain")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/NightHandoffCard, "night_handoff")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/NeonAfterImageCard, "neon_after_image")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/FinalOverdriveCard, "final_over_drive")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/WrongSideOfTheGlassCard, "wrong_side_of_the_glass")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/MaskFrequency, "mask_frequency")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/IronMask, "iron_mask")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/RooftopGetaway, "rooftop_getaway")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/QuietExit, "quiet_exit")
	register_song_card($MainLayout/ScrollContainer/SongListMargin/SongList/SmokeAndMirrors, "smoke_and_mirrors")

	# Connect Play button.
	connect_button($MainLayout/SongInfo/PlayButton, _on_play_button_pressed)

	# Connect menu buttons.
	connect_button($MenuPanel/VBoxContainer/SettingsButton, _on_settings_button_pressed)
	connect_button($MenuPanel/VBoxContainer/MainMenuButton, _on_main_menu_button_pressed)
	connect_button($MenuPanel/VBoxContainer/RecordsButton, _on_records_button_pressed)
	connect_button($MenuPanel/VBoxContainer/CloseButton, _on_close_button_pressed)

	# Button animations.
	ButtonTween.add_button($TopBar/BackButton)
	ButtonTween.add_button($TopBar/MenuButton)
	ButtonTween.add_button($MainLayout/SongInfo/PlayButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/SettingsButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/MainMenuButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/RecordsButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/CloseButton)

# MOUSE FILTER SETTINGS
	$MenuOverlay.mouse_filter = Control.MOUSE_FILTER_STOP
	$MenuPanel.mouse_filter = Control.MOUSE_FILTER_STOP
	$MenuPanel/PanelBackground.mouse_filter = Control.MOUSE_FILTER_IGNORE

# Hide menu initially.
	$MenuOverlay.hide()
	$MenuPanel.hide()

	# Wait for card layouts to finish.
	await get_tree().process_frame
	
	# Update all reusable lock UIs.
	update_all_song_locks()

	# Initial song selection.
	_select_song("phantom")


# Button connections
func connect_button(button: BaseButton, callback: Callable) -> void:
	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)


# Register song cards
func register_song_card(card: Control, song_id: String) -> void:
	song_cards[song_id] = card

	connect_card(card, _on_song_card_input.bind(song_id))
	setup_card_hover(card)


# Card connections
func connect_card(card: Control, callback: Callable) -> void:
	# PASS allows mouse-wheel events to reach ScrollContainer.
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	set_card_children_mouse_filter(card)

	if not card.gui_input.is_connected(callback):
		card.gui_input.connect(callback)


func set_card_children_mouse_filter(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE

		set_card_children_mouse_filter(child)


# Card animation
func animate_card(card: Control, target_scale: Vector2) -> void:
	if card_tweens.has(card):
		var old_tween: Tween = card_tweens[card]

		if old_tween.is_running():
			old_tween.kill()

	card.pivot_offset = card.size / 2.0

	var tween := create_tween()
	card_tweens[card] = tween

	tween.tween_property(
		card,
		"scale",
		target_scale,
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Pause input
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		ButtonTween.animate_press_effect($TopBar/MenuButton)
		toggle_menu()
		get_viewport().set_input_as_handled()


# Card input
func is_card_press(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	elif event is InputEventScreenTouch:
		return event.pressed

	return false


func _on_song_card_input(event: InputEvent, song_id: String) -> void:
	if is_card_press(event):
		_select_song(song_id)


# Song unlock status
func is_song_unlocked(song_id: String) -> bool:
	if not GameData.SONGS.has(song_id):
		return false

	return bool(GameData.SONGS[song_id].get("unlocked", false))


# Update one song's reusable lock UI
func update_song_lock(card: Control, song_id: String) -> void:
	if not GameData.SONGS.has(song_id):
		return

	var lock_ui: Control = card.get_node_or_null("SongLockUI")

	# Cards without a lock UI are allowed.
	if lock_ui == null:
		return

	var song: Dictionary = GameData.SONGS[song_id]
	var unlocked: bool = is_song_unlocked(song_id)

	lock_ui.visible = not unlocked

	# Update required ECHO amount.
	if lock_ui.has_method("set_required_echo"):
		lock_ui.call("set_required_echo", int(song.get("price", 300)))


# Update every registered song lock
func update_all_song_locks() -> void:
	for song_id in song_cards.keys():
		var card: Control = song_cards[song_id]
		update_song_lock(card, str(song_id))


# Song selection
func _select_song(song_id: String) -> void:
	if not GameData.SONGS.has(song_id):
		push_error("Song not found in GameData: " + song_id)
		return

	# Prevent selecting locked songs.
	if not is_song_unlocked(song_id):
		print("Song is locked: ", song_id)
		SoundManager.play("disabled")
		return

	if not song_cards.has(song_id):
		push_error("Song card not registered: " + song_id)
		return

	selected_song_id = song_id
	GameData.selected_song_id = song_id

	var song: Dictionary = GameData.SONGS[song_id]
	$MainLayout/SongInfo/SongCover.texture = song.get("cover") as Texture2D

	# Song preview and timer.
	var audio_path: String = str(song.get("audio", ""))
	var preview_audio: AudioStream = load(audio_path) as AudioStream

	if preview_audio != null:
		AudioManager.play_preview(preview_audio, preview_duration)
	else:
		push_error("Could not load song preview: " + audio_path)

	# Song information.
# Song information.
	var title: String = str(song.get("title", "UNKNOWN SONG"))
	var bpm: String = str(song.get("bpm", "—"))
	var genre: String = str(song.get("genre", "UNKNOWN GENRE"))
	var key: String = str(song.get("key", "—"))

	$MainLayout/SongInfo/SongTitle.text = title

	$MainLayout/SongInfo/SongDetails.text = "BPM: %s  |  GENRE: %s  |  %s" % [
		bpm,
		genre,
		key
	]

	selected_card = song_cards[song_id]

	# Update card backgrounds, scale, and Z-index.
	for id in song_cards.keys():
		var card: Control = song_cards[id]
		var style := StyleBoxTexture.new()

		if id == song_id:
			style.texture = load("res://assets/UI/panelpress.png")
			card.z_index = 10
			animate_card(card, Vector2(1.0, 1.10))
		else:
			style.texture = load("res://assets/UI/panelnormal.png")
			card.z_index = 0
			animate_card(card, Vector2.ONE)

		style.content_margin_left = 20
		card.add_theme_stylebox_override("panel", style)


# Card hover animations
func setup_card_hover(card: Control) -> void:
	card.mouse_entered.connect(func():
		if card != selected_card:
			card.z_index = 10
			animate_card(card, Vector2(1.0, 1.10))
	)

	card.mouse_exited.connect(func():
		if card != selected_card:
			card.z_index = 0
			animate_card(card, Vector2.ONE)
	)


# Play transition
func play_transition() -> void:
	$SlashRect.visible = true
	$TransitionAnimation.play("slash_transition")


# Play button
func _on_play_button_pressed() -> void:
	TransitionManager.change_scene_with_transition("res://scenes/song_details.tscn")


# Menu controls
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


# Back button
func _on_back_button_pressed() -> void:
	SoundManager.play("back", -10.0)
	AudioManager.stop_preview()
	TransitionManager.change_scene_with_transition("res://scenes/HubMenu.tscn")


# Menu button
func _on_menu_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	toggle_menu()


# Settings button
func _on_settings_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	# Remember the current scene.
	GameData.previous_scene_path = get_tree().current_scene.scene_file_path
	# Keep the song preview paused.
	AudioManager.pause_preview()
	# Resume normal menu BGM while Settings is open.
	AudioManager.resume_menu_bgm()
	TransitionManager.change_scene_with_transition(
		"res://scenes/Settings.tscn"
	)


# Records button
func _on_records_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	GameData.previous_scene_path = get_tree().current_scene.scene_file_path
	TransitionManager.change_scene_with_transition(
		"res://scenes/records.tscn"
	)



# Main menu button
func _on_main_menu_button_pressed() -> void:
	close_menu()
	AudioManager.stop_preview()
	AudioManager.resume_menu_bgm()
	TransitionManager.change_scene_with_transition("res://scenes/main_menu.tscn")


# Close button
func _on_close_button_pressed() -> void:
	close_menu()
