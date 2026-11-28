extends Control

@onready var category_title: Label = $MainPanel/ContentPanel/CategoryTitle
@onready var settings_content: VBoxContainer = $MainPanel/ContentPanel/SettingsContent

@onready var audio_button: Button = $MainPanel/CategoryPanel/AudioButton
@onready var gameplay_button: Button = $MainPanel/CategoryPanel/GameplayButton
@onready var display_button: Button = $MainPanel/CategoryPanel/DisplayButton
@onready var controls_button: Button = $MainPanel/CategoryPanel/ControlsButton

@onready var back_button: Button = $BackButton
@onready var reset_button: Button = $MainPanel/ContentPanel/ResetButton

var body_font: Font = load("res://assets/fonts/rajdhani.bold.ttf")
var title_font: Font = load("res://assets/fonts/BebasNeue-Regular.ttf")


func _ready() -> void:
	# CATEGORY TITLE TEXT
	set_black_text(category_title)
	category_title.add_theme_font_override("font", title_font)
	category_title.add_theme_font_size_override("font_size", 60)
	category_title.add_theme_color_override("font_color", Color("#E8B923"))
	category_title.add_theme_color_override("font_outline_color", Color.BLACK)
	category_title.add_theme_constant_override("outline_size", 6)
	
	settings_content.custom_minimum_size = Vector2(560, 0)
	
	ButtonTween.add_button(audio_button)
	ButtonTween.add_button(gameplay_button)
	ButtonTween.add_button(display_button)
	ButtonTween.add_button(controls_button)
	ButtonTween.add_button(back_button)
	ButtonTween.add_button(reset_button)
	

	if not audio_button.pressed.is_connected(_on_audio_pressed):
		audio_button.pressed.connect(_on_audio_pressed)

	if not gameplay_button.pressed.is_connected(_on_gameplay_pressed):
		gameplay_button.pressed.connect(_on_gameplay_pressed)

	if not display_button.pressed.is_connected(_on_display_pressed):
		display_button.pressed.connect(_on_display_pressed)

	if not controls_button.pressed.is_connected(_on_controls_pressed):
		controls_button.pressed.connect(_on_controls_pressed)

	if not back_button.pressed.is_connected(_on_back_button_pressed):
		back_button.pressed.connect(_on_back_button_pressed)

	show_category("Audio")


# BLACK TEXT HELPER

func set_black_text(label: Label) -> void:
	label.add_theme_font_override("font", body_font)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color.BLACK)
	label.add_theme_color_override("font_hover_color", Color.BLACK)
	label.add_theme_color_override("font_focus_color", Color.BLACK)
	label.add_theme_color_override("font_pressed_color", Color.BLACK)
	label.add_theme_color_override("font_outline_color", Color("#FF0000"))
	label.add_theme_constant_override("outline_size", 1)

# STYLE HELPERS

func make_svg_texture(svg: String) -> Texture2D:
	var image := Image.new()
	var error := image.load_svg_from_string(svg)

	if error != OK:
		push_error("Failed to create settings texture.")
		return null

	return ImageTexture.create_from_image(image)


func style_checkbox(toggle: CheckBox) -> void:
	var checked_icon := make_svg_texture("""
	<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
		<rect x="2" y="2" width="20" height="20" rx="2" fill="#111111"/>
		<path d="M6 12 L10 16 L18 7" fill="none" stroke="#FFFFFF" stroke-width="2.5"/>
	</svg>
	""")

	var unchecked_icon := make_svg_texture("""
	<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
		<rect x="2" y="2" width="20" height="20" rx="2" fill="#FFFFFF" stroke="#FF0000" stroke-width="2"/>
	</svg>
	""")

	toggle.add_theme_icon_override("checked", checked_icon)
	toggle.add_theme_icon_override("unchecked", unchecked_icon)
	toggle.add_theme_color_override("font_color", Color("#111111"))
	toggle.add_theme_color_override("font_hover_color", Color("#FF0000"))


func style_slider(slider: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#BBBBBB")
	track.set_corner_radius_all(5)
	track.content_margin_top = 3
	track.content_margin_bottom = 3

	var filled_track := StyleBoxFlat.new()
	filled_track.bg_color = Color("#111111")
	filled_track.set_corner_radius_all(5)
	filled_track.content_margin_top = 3
	filled_track.content_margin_bottom = 3

	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", filled_track)
	slider.add_theme_stylebox_override("grabber_area_highlight", filled_track)

	var grabber := make_svg_texture("""
	<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20">
		<circle cx="10" cy="10" r="8" fill="#FF0000"/>
		<circle cx="10" cy="10" r="3" fill="#FFFFFF"/>
	</svg>
	""")

	slider.add_theme_icon_override("grabber", grabber)
	slider.add_theme_icon_override("grabber_highlight", grabber)


# CATEGORY BUTTONS

func _on_audio_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	show_category("Audio")


func _on_gameplay_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	show_category("Gameplay")


func _on_display_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	show_category("Display")


func _on_controls_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	show_category("Controls")


# CATEGORY DISPLAY

func show_category(category: String) -> void:
	category_title.text = category.to_upper()

	for child in settings_content.get_children():
		settings_content.remove_child(child)
		child.queue_free()

	match category:
		"Audio":
			show_audio_settings()

		"Gameplay":
			show_gameplay_settings()

		"Display":
			show_display_settings()

		"Controls":
			show_controls_settings()


# AUDIO SETTINGS

func show_audio_settings() -> void:
	create_volume_slider("Master Volume", "Master")
	create_volume_slider("Music Volume", "Music")
	create_volume_slider("SFX Volume", "SFX")
	create_volume_slider("Hit Sound Volume", "HitSound")

	create_audio_offset_slider()


func create_volume_slider(setting_name: String, bus_name: String) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Audio bus not found: " + bus_name)
		return

	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 45
	row.add_theme_constant_override("separation", 10)

	var label := Label.new()
	label.text = setting_name
	label.custom_minimum_size.x = 240
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	set_black_text(label)

	var slider := HSlider.new()
	slider.custom_minimum_size = Vector2(220, 40)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = AudioServer.get_bus_volume_linear(bus_index) * 100.0
	style_slider(slider)

	var value_label := Label.new()
	value_label.custom_minimum_size.x = 80
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value_label.text = str(roundi(slider.value)) + "%"
	set_black_text(value_label)

	slider.value_changed.connect(
		func(value: float):
			AudioServer.set_bus_volume_linear(
				bus_index,
				value / 100.0
			)

			value_label.text = str(roundi(value)) + "%"

			SaveManager.save_game()
	)

	row.add_child(label)
	row.add_child(slider)
	row.add_child(value_label)

	settings_content.add_child(row)


# AUDIO OFFSET

func create_audio_offset_slider() -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 45
	row.add_theme_constant_override("separation", 10)

	var label := Label.new()
	label.text = "Audio Offset"
	label.custom_minimum_size.x = 240
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	set_black_text(label)

	var slider := HSlider.new()
	slider.custom_minimum_size = Vector2(220, 40)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.min_value = -200
	slider.max_value = 200
	slider.step = 5
	slider.value = AudioManager.audio_offset_ms
	style_slider(slider)

	var value_label := Label.new()
	value_label.custom_minimum_size.x = 80
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value_label.text = "%d ms" % roundi(slider.value)
	set_black_text(value_label)

	slider.value_changed.connect(
		func(value: float):
			AudioManager.audio_offset_ms = value
			value_label.text = "%d ms" % roundi(value)

			SaveManager.save_game()
	)

	row.add_child(label)
	row.add_child(slider)
	row.add_child(value_label)

	settings_content.add_child(row)


# BACK BUTTON

func _on_back_button_pressed() -> void:
	SoundManager.play("back", -10.0)

	if GameData.previous_scene_path == "res://scenes/song_select.tscn" \
	or GameData.previous_scene_path == "res://scenes/song_details.tscn":

		AudioManager.pause_menu_bgm()
		AudioManager.resume_preview()

		TransitionManager.change_scene_with_transition(
			GameData.previous_scene_path
		)
		return

	if GameData.previous_scene_path != "":
		TransitionManager.change_scene_with_transition(
			GameData.previous_scene_path
		)
	else:
		TransitionManager.change_scene_with_transition(
			"res://scenes/main_menu.tscn"
		)


# GAMEPLAY SETTINGS

func show_gameplay_settings() -> void:
	create_gameplay_toggle(
		"Hit Sound",
		GameData.hit_sound_enabled,
		func(value: bool):
			GameData.hit_sound_enabled = value
			SaveManager.save_game()
	)

	create_gameplay_toggle(
		"Background Dim",
		GameData.background_dim_enabled,
		func(value: bool):
			GameData.background_dim_enabled = value
			SaveManager.save_game()
	)

	create_gameplay_toggle(
		"Hit Effects",
		GameData.hit_effects_enabled,
		func(value: bool):
			GameData.hit_effects_enabled = value
			SaveManager.save_game()
	)


func create_gameplay_toggle(
	setting_name: String,
	current_value: bool,
	callback: Callable
) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 55

	var label := Label.new()
	label.text = setting_name
	label.custom_minimum_size.x = 250
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	set_black_text(label)

	var toggle := CheckBox.new()
	style_checkbox(toggle)
	toggle.button_pressed = current_value
	toggle.toggled.connect(callback)

	row.add_child(label)
	row.add_child(toggle)

	settings_content.add_child(row)


# DISPLAY SETTINGS

func show_display_settings() -> void:
	# Fullscreen (PC only)
	if OS.has_feature("pc"):
		create_display_toggle(
			"Fullscreen",
			DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN,
			func(value: bool):
				set_fullscreen(value)
		)

	# VSync (PC + Mobile)
	create_display_toggle(
		"VSync",
		DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED,
		func(value: bool):
			set_vsync(value)
	)

	# FPS Display (PC + Mobile)
	create_display_toggle(
		"FPS Display",
		GameData.fps_display_enabled,
		func(value: bool):
			GameData.fps_display_enabled = value
			SaveManager.save_game()
	)


func create_display_toggle(
	setting_name: String,
	current_value: bool,
	callback: Callable
) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 55

	var label := Label.new()
	label.text = setting_name
	label.custom_minimum_size.x = 250
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	set_black_text(label)

	var toggle := CheckBox.new()
	style_checkbox(toggle)
	toggle.button_pressed = current_value
	toggle.toggled.connect(callback)

	row.add_child(label)
	row.add_child(toggle)

	settings_content.add_child(row)


func set_fullscreen(enabled: bool) -> void:
	if enabled:
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN
		)
	else:
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_WINDOWED
		)

	SaveManager.save_game()


func set_vsync(enabled: bool) -> void:
	if enabled:
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED
		)
	else:
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_DISABLED
		)

	SaveManager.save_game()


# CONTROLS SETTINGS

func show_controls_settings() -> void:
	if OS.has_feature("pc"):
		create_control_section("KEYBOARD CONTROLS")

		create_control_row("Lane 1", "D")
		create_control_row("Lane 2", "F")
		create_control_row("Lane 3", "J")
		create_control_row("Lane 4", "K")
		create_control_row("Pause", "ESC")

	else:
		create_control_section("MOBILE CONTROLS")

		create_control_row("Lane 1", "Tap")
		create_control_row("Lane 2", "Tap")
		create_control_row("Lane 3", "Tap")
		create_control_row("Lane 4", "Tap")

		var info_label := Label.new()
		info_label.text = "Tap a lane button to hit notes."
		info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		set_black_text(info_label)
		info_label.add_theme_font_size_override("font_size", 24)

		settings_content.add_child(info_label)


func create_control_section(section_name: String) -> void:
	var label := Label.new()
	label.text = section_name
	set_black_text(label)
	label.add_theme_font_size_override("font_size", 32)
	label.custom_minimum_size.y = 45

	settings_content.add_child(label)


func create_control_row(control_name: String, key_name: String) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 36
	row.add_theme_constant_override("separation", 15)

	var name_label := Label.new()
	name_label.text = control_name
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	set_black_text(name_label)

	var key_label := Label.new()
	key_label.text = key_name
	key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	key_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	key_label.custom_minimum_size.x = 100
	set_black_text(key_label)

	row.add_child(name_label)
	row.add_child(key_label)

	settings_content.add_child(row)


# RESET SETTINGS

func _on_reset_button_pressed() -> void:
	# AUDIO DEFAULTS
	for bus_name in ["Master", "Music", "SFX", "HitSound"]:
		var bus_index := AudioServer.get_bus_index(bus_name)

		if bus_index != -1:
			AudioServer.set_bus_volume_linear(bus_index, 1.0)

	AudioManager.audio_offset_ms = 0.0

	# GAMEPLAY DEFAULTS
	GameData.hit_sound_enabled = true
	GameData.background_dim_enabled = true
	GameData.hit_effects_enabled = true

	# DISPLAY DEFAULTS
	GameData.fps_display_enabled = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)

	if OS.has_feature("pc"):
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN
		)

	# SAVE RESET SETTINGS
	SaveManager.save_game()

	# REFRESH CURRENT CATEGORY
	var current_category := category_title.text.capitalize()
	show_category(current_category)

	SoundManager.play("menu_select", -15.0)
