
extends Control


func _ready() -> void:
	
	# AUDIO
	AudioManager.stop_preview()
	AudioManager.resume_menu_bgm()

	# LOAD PLAYER DATA
	SaveManager.load_game()

	$TopBar/NamePanel/PlayerNameLabel.text = GameData.player_name
	$TopBar/EchoCounter.update_echo_display()

	# CONNECT TOP BAR BUTTONS
	connect_button($TopBar/MenuButton, _on_menu_button_pressed)

	# CONNECT BOTTOM NAVIGATION BUTTONS
	connect_button($BottomNavigation/PlayButton, _on_play_button_pressed)
	connect_button($BottomNavigation/ShopButton, _on_shop_button_pressed)

	# CONNECT MENU PANEL BUTTONS
	connect_button($MenuPanel/VBoxContainer/ProfileButton, _on_profile_button_pressed)
	connect_button($MenuPanel/VBoxContainer/ChangeNameButton, _on_change_name_button_pressed)
	connect_button($MenuPanel/VBoxContainer/RecordsButton, _on_records_button_pressed)
	connect_button($MenuPanel/VBoxContainer/SettingsButton, _on_settings_button_pressed)
	connect_button($MenuPanel/VBoxContainer/MainMenuButton, _on_main_menu_button_pressed)
	connect_button($MenuPanel/VBoxContainer/CloseButton, _on_close_button_pressed)

	# BUTTON ANIMATIONS
	ButtonTween.add_button($BottomNavigation/PlayButton)
	ButtonTween.add_button($BottomNavigation/ShopButton)
	ButtonTween.add_button($TopBar/MenuButton)

	ButtonTween.add_button($MenuPanel/VBoxContainer/ProfileButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/ChangeNameButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/RecordsButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/SettingsButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/MainMenuButton)
	ButtonTween.add_button($MenuPanel/VBoxContainer/CloseButton)

	# CHANGE NAME BUTTON ANIMATIONS
	ButtonTween.add_button($ChangeNameOverlay/CancelButton)
	ButtonTween.add_button($ChangeNameOverlay/ConfirmButton)

	# PROFILE BUTTON ANIMATION
	ButtonTween.add_button($ProfileOverlay/ProfileCloseButton)

	# MOUSE FILTER SETTINGS
	$MenuOverlay.mouse_filter = Control.MOUSE_FILTER_STOP
	$MenuPanel.mouse_filter = Control.MOUSE_FILTER_STOP
	$MenuPanel/PanelBackground.mouse_filter = Control.MOUSE_FILTER_IGNORE

	$ChangeNameOverlay.mouse_filter = Control.MOUSE_FILTER_STOP
	$ChangeNameOverlay/Background.mouse_filter = Control.MOUSE_FILTER_STOP

	$ProfileOverlay.mouse_filter = Control.MOUSE_FILTER_STOP
	$ProfileOverlay/Background.mouse_filter = Control.MOUSE_FILTER_STOP

	# HIDE OVERLAYS INITIALLY
	$MenuOverlay.hide()
	$MenuPanel.hide()
	$ChangeNameOverlay.hide()
	$ProfileOverlay.hide()
	
	# CODENAME INPUT SETTINGS
	$ChangeNameOverlay/NameInput.placeholder_text = "ENTER NEW CODENAME"

	$ChangeNameOverlay/NameInput.add_theme_color_override(
		"font_placeholder_color",
		Color("#777777")
	)

	$ChangeNameOverlay/NameInput.add_theme_color_override(
		"font_color",
		Color("#FFFFFF")
	)


# BUTTON CONNECTIONS
func connect_button(button: BaseButton, callback: Callable) -> void:
	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)


# ESC KEY
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not event.is_echo():
		ButtonTween.animate_press_effect($TopBar/MenuButton)
		toggle_menu()
		get_viewport().set_input_as_handled()


# PLAY BUTTON
func _on_play_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	TransitionManager.change_scene_with_transition(
		"res://scenes/song_select.tscn"
	)


# SHOP BUTTON
func _on_shop_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	TransitionManager.change_scene_with_transition(
		"res://scenes/shop.tscn"
	)


# MENU TOGGLE
func toggle_menu() -> void:
	var should_open: bool = not $MenuPanel.visible

	$MenuOverlay.visible = should_open
	$MenuPanel.visible = should_open


# BURGER BUTTON
func _on_menu_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	toggle_menu()


# CLOSE MENU BUTTON
func _on_close_button_pressed() -> void:
	close_menu()


func close_menu() -> void:
	$MenuOverlay.hide()
	$MenuPanel.hide()


# MAIN MENU BUTTON
func _on_main_menu_button_pressed() -> void:
	close_menu()
	SoundManager.play("menu_select", -15.0)
	TransitionManager.change_scene_with_transition(
		"res://scenes/main_menu.tscn"
	)


# PROFILE BUTTON
func _on_profile_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)

	# UPDATE PROFILE INFORMATION
	$ProfileOverlay/PlayerName.text = \
		GameData.player_name

	$ProfileOverlay/Echo.text = \
		str(GameData.echo)

	$ProfileOverlay/SongsUnlocked.text = \
		str(SaveManager.unlocked_songs.size())

	# SHOW PROFILE
	$ProfileOverlay.show()


# CLOSE PROFILE BUTTON
# Connected through Inspector signal.
func _on_profile_close_button_pressed() -> void:
	SoundManager.play("back", -10.0)
	$ProfileOverlay.hide()


# CHANGE NAME BUTTON
func _on_change_name_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)

	# UPDATE CURRENT CODENAME
	$ChangeNameOverlay/CurrentName.text = \
		GameData.player_name

	# CLEAR INPUT
	$ChangeNameOverlay/NameInput.text = ""

	# SHOW POPUP
	$ChangeNameOverlay.show()

	# FOCUS INPUT
	$ChangeNameOverlay/NameInput.grab_focus()


# CANCEL NAME CHANGE
# Connected through Inspector signal.
func _on_cancel_button_pressed() -> void:
	SoundManager.play("back", -10.0)
	$ChangeNameOverlay.hide()


# CONFIRM NAME CHANGE
# Connected through Inspector signal.
func _on_confirm_button_pressed() -> void:
	var new_name: String = $ChangeNameOverlay/NameInput.text.strip_edges()

	# PREVENT EMPTY NAMES
	if new_name.is_empty():
		SoundManager.play("back", -10.0)
		$ChangeNameOverlay/NameInput.grab_focus()
		return

	# SAVE NEW CODENAME
	GameData.player_name = new_name
	SaveManager.save_game()

	# UPDATE HUB PLAYER NAME
	$TopBar/NamePanel/PlayerNameLabel.text = GameData.player_name

	# CLOSE POPUP
	SoundManager.play("menu_select", -15.0)
	$ChangeNameOverlay.hide()


# RECORDS BUTTON
func _on_records_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	GameData.previous_scene_path = get_tree().current_scene.scene_file_path
	TransitionManager.change_scene_with_transition(
		"res://scenes/records.tscn"
	)


# SETTINGS BUTTON
func _on_settings_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	GameData.previous_scene_path = get_tree().current_scene.scene_file_path
	TransitionManager.change_scene_with_transition(
		"res://scenes/Settings.tscn"
	)
