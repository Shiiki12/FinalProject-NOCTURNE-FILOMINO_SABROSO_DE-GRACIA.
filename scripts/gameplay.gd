extends Control

@onready var dark_overlay: ColorRect = $DarkOverlay
@onready var sparkle_overlay: ColorRect = $SparkleOverlay
@onready var aura_overlay: ColorRect = $AuraOverlay
@onready var atmosphere_overlay: ColorRect = $AtmosphereOverlay

@onready var lane_left_edge: Line2D = $LaneLeftEdge
@onready var lane_right_edge: Line2D = $LaneRightEdge
@onready var lane_divider_1: Line2D = $LaneDivider1
@onready var lane_divider_2: Line2D = $LaneDivider2
@onready var lane_divider_3: Line2D = $LaneDivider3

var tutorial_step: int = 0
var tutorial_practice_active: bool = false
var tutorial_practice_time: float = 0.0
var tutorial_practice_type: String = ""

var original_left_edge_color: Color
var original_right_edge_color: Color
var original_divider_1_color: Color
var original_divider_2_color: Color
var original_divider_3_color: Color


var aura_time: float = 0.0
var song_completed: bool = false

# SONG PROGRESS DISPLAY
var progress_layer: CanvasLayer
var progress_bar: ProgressBar
var elapsed_time_label: Label
var total_time_label: Label
var remaining_time_label: Label
var song_duration: float = 0.0

var score_quality_total: float = 0.0
var score_judgment_count: int = 0
var perfect_count: int = 0
var great_count: int = 0
var good_count: int = 0
var miss_count: int = 0

var countdown_finished: bool = false
var countdown_timer: float = 3.0

var BPM: float = 134.0
var BEAT_INTERVAL: float = 60.0 / BPM
var NOTE_SPEED: float = 200.0

const HIT_LINE_Y: float = 560.0
const NOTE_SPAWN_Y: float = 120.0

var NOTE_TRAVEL_TIME: float = (
	HIT_LINE_Y - NOTE_SPAWN_Y
) / NOTE_SPEED

const SONG_OFFSET: float = 0.0

const NOTE_SCENE = preload("res://scenes/note.tscn")
const HOLD_NOTE_SCENE = preload("res://scenes/hold_note.tscn")
const SONG_TIMER_FONT: Font = preload("res://assets/fonts/orbitron.bold.ttf")

# BUTTON TEXTURES
const ORIGINAL_KEY_TEXTURE: Texture2D = preload("res://assets/UI/ComboGlow/keys.png")
const COMBO_GLOW_LOW: Texture2D = preload("res://assets/UI/ComboGlow/GlowLow.png")
const COMBO_GLOW_MEDIUM: Texture2D = preload("res://assets/UI/ComboGlow/GlowMedium.png")
const COMBO_GLOW_HIGH: Texture2D = preload("res://assets/UI/ComboGlow/GlowHigh.png")

# BUTTON SIZES
const KEY_BUTTON_SIZE := Vector2(141.0, 121.0)
const GLOW_LOW_SIZE := Vector2(150.0, 134.0)
const GLOW_MEDIUM_SIZE := Vector2(166.0, 149.0)
const GLOW_HIGH_SIZE := Vector2(182.0, 170.0)

# BUTTON ANIMATION
const KEY_PRESS_SCALE := Vector2(1.05, 1.05)
const KEY_TWEEN_DURATION: float = 0.08
const KEY_PRESSED_COLOR: Color = Color("#FFD60A")

var original_button_textures: Dictionary = {}
var original_button_positions: Dictionary = {}
var pressed_buttons: Dictionary = {}
var key_tweens: Dictionary = {}

var song_position: float = 0.0
var next_beat_time: float = 0.0
var beat_count: int = 0

var song_chart: Array = []
var chart_index: int = 0

var flash_color = Color("#FF0000")
var original_colors: Dictionary = {}
var lane_flash_tweens: Dictionary = {}

var score: int = 0
var hold_tick_total: int = 0
var current_hold_score: int = 0

const PERFECT_SCORE: int = 1000
const GREAT_SCORE: int = 700
const GOOD_SCORE: int = 400

var combo: int = 0
var max_combo: int = 0
var game_finished: bool = false

const RESULTS_SCENE = preload("res://scenes/results.tscn")
var hold_judgment: String = "PERFECT"
var judgement_tween: Tween

var notes_in_judgement_zone: Array[Area2D] = []

var judgement_colors = {
	"PERFECT": Color("#FFD60A"),
	"GREAT": Color("#A855F7"),
	"GOOD": Color("#00D9FF"),
	"MISS": Color("#FF0000")
}




func setup_selected_song() -> void:
	GameData.result_reward_claimed = false

	# Tutorial mode will use its own chart setup.
	if GameData.tutorial_mode:
		var tutorial_song_id: String = "phantom"
		var tutorial_audio_path: String = GameData.SONGS[tutorial_song_id]["audio"]
		var tutorial_audio_stream = load(tutorial_audio_path)

		if tutorial_audio_stream != null:
			$MusicPlayer.stream = tutorial_audio_stream
		else:
			push_error("Could not load Phantom Thief's Call!")

		BPM = 134.0
		BEAT_INTERVAL = 60.0 / BPM
		NOTE_SPEED = GameData.DIFFICULTY_SPEEDS["EASY"]

		NOTE_TRAVEL_TIME = (
			HIT_LINE_Y - NOTE_SPAWN_Y
		) / NOTE_SPEED

		print("NOCTURNE: Tutorial mode using Phantom Thief's Call.")
		return

	var song_id: String = GameData.selected_song_id
	var difficulty: String = GameData.selected_difficulty

	if not ChartData.charts.has(song_id):
		push_error("Song not found in ChartData: " + song_id)
		return

	if not ChartData.charts[song_id].has(difficulty):
		push_error("Difficulty not found: " + difficulty)
		return

	var selected_chart: Array = ChartData.charts[song_id][difficulty]

	if selected_chart.is_empty():
		push_warning("Chart is empty: " + song_id + " - " + difficulty)
		return

	var audio_path: String = GameData.SONGS[song_id]["audio"]
	var audio_stream = load(audio_path)

	if audio_stream == null:
		push_error("Could not load song audio: " + audio_path)
		return

	$MusicPlayer.stream = audio_stream

	song_chart = selected_chart.duplicate(true)

	for i in range(1, song_chart.size()):
		if song_chart[i][0] < song_chart[i - 1][0]:
			push_warning(
				"Chart timestamps are out of order at entry: "
				+ str(i)
			)

	BPM = float(GameData.SONGS[song_id]["bpm"])
	BEAT_INTERVAL = 60.0 / BPM
	NOTE_SPEED = GameData.DIFFICULTY_SPEEDS[difficulty]

	NOTE_TRAVEL_TIME = (
		HIT_LINE_Y - NOTE_SPAWN_Y
	) / NOTE_SPEED



func update_mobile_controls() -> void:
	var is_mobile: bool = (
		OS.has_feature("mobile")
		or OS.has_feature("android")
		or OS.has_feature("ios")
		or OS.has_feature("web_android")
		or OS.has_feature("web_ios")
	)

	print("NOCTURNE mobile detected: ", is_mobile)

	var button_names: Array[String] = [
		"DButton",
		"FButton",
		"JButton",
		"KButton"
	]

	for button_name in button_names:
		var button := get_node_or_null(
			"GameUI/" + button_name
		) as TextureRect

		if button == null:
			push_warning("Button not found: " + button_name)
			continue

		button.visible = true
		button.modulate = Color.WHITE
		button.self_modulate = Color.WHITE

		var key_label := button.get_node_or_null(
			"KeyLabel"
		) as CanvasItem

		if key_label != null:
			key_label.visible = not is_mobile


# CACHE ORIGINAL BUTTON TEXTURES AND POSITIONS
func cache_button_textures() -> void:
	var button_names = [
		"DButton",
		"FButton",
		"JButton",
		"KButton"
	]

	for button_name in button_names:
		var button := get_node_or_null(
			"GameUI/" + button_name
		) as TextureRect

		if button == null:
			push_warning("Button not found: " + button_name)
			continue

		original_button_textures[button_name] = ORIGINAL_KEY_TEXTURE
		original_button_positions[button_name] = button.position
		pressed_buttons[button_name] = false

		button.texture = ORIGINAL_KEY_TEXTURE
		button.size = KEY_BUTTON_SIZE
		button.pivot_offset = KEY_BUTTON_SIZE / 2.0


# GET THE CORRECT GLOW TEXTURE SIZE
func get_combo_glow_size() -> Vector2:
	if combo >= 50:
		return GLOW_HIGH_SIZE
	elif combo >= 21:
		return GLOW_MEDIUM_SIZE
	else:
		return GLOW_LOW_SIZE

func update_sparkle_intensity() -> void:
	var intensity: float = 0.0

	if combo >= 50:
		intensity = 1.0
	elif combo >= 40:
		intensity = 0.65
	elif combo >= 30:
		intensity = 0.35
	elif combo >= 20:
		intensity = 0.15

	var shader_material := sparkle_overlay.material as ShaderMaterial

	if shader_material:
		shader_material.set_shader_parameter(
			"sparkle_intensity",
			intensity
		)


func update_aura_intensity() -> void:
	var intensity: float = 0.0

	if combo >= 100:
		intensity = 0.60
	elif combo >= 50:
		intensity = 0.40
	elif combo >= 30:
		intensity = 0.25

	var shader_material := $AuraOverlay.material as ShaderMaterial

	if shader_material:
		shader_material.set_shader_parameter(
			"aura_intensity",
			intensity
		)

func update_atmosphere_intensity() -> void:
	var intensity: float = 0.50

	if combo >= 100:
		intensity = 1.40
	elif combo >= 50:
		intensity = 1.10
	elif combo >= 30:
		intensity = 0.80

	var atmosphere_material := atmosphere_overlay.material as ShaderMaterial

	if atmosphere_material:
		atmosphere_material.set_shader_parameter(
			"atmosphere_intensity",
			intensity
		)

func update_lane_edge_colors() -> void:
	var alpha: float = 0.0

	if combo >= 100:
		alpha = 0.60
	elif combo >= 50:
		alpha = 0.40
	elif combo >= 30:
		alpha = 0.25

	if combo < 30:
		lane_left_edge.default_color = original_left_edge_color
		lane_right_edge.default_color = original_right_edge_color

		lane_divider_1.default_color = original_divider_1_color
		lane_divider_2.default_color = original_divider_2_color
		lane_divider_3.default_color = original_divider_3_color
	else:
		var gold_color := Color(1.0, 0.65, 0.05, alpha)

		lane_left_edge.default_color = gold_color
		lane_right_edge.default_color = gold_color

		lane_divider_1.default_color = gold_color
		lane_divider_2.default_color = gold_color
		lane_divider_3.default_color = gold_color

# UPDATE PRESSED BUTTON TEXTURES BASED ON COMBO
func update_combo_glow() -> void:
	var pressed_texture: Texture2D
	var pressed_size: Vector2

	if combo >= 50:
		pressed_texture = COMBO_GLOW_HIGH
		pressed_size = GLOW_HIGH_SIZE
	elif combo >= 21:
		pressed_texture = COMBO_GLOW_MEDIUM
		pressed_size = GLOW_MEDIUM_SIZE
	else:
		pressed_texture = COMBO_GLOW_LOW
		pressed_size = GLOW_LOW_SIZE

	var button_names = [
		"DButton",
		"FButton",
		"JButton",
		"KButton"
	]

	for button_name in button_names:
		var button := get_node_or_null(
			"GameUI/" + button_name
		) as TextureRect

		if button == null:
			continue

		var original_position: Vector2 = original_button_positions.get(
			button_name,
			button.position
		)

		var center: Vector2 = original_position + KEY_BUTTON_SIZE / 2.0

		if pressed_buttons.get(button_name, false):
			if key_tweens.has(button_name):
				var old_tween: Tween = key_tweens[button_name]

				if old_tween and old_tween.is_running():
					old_tween.kill()

			button.texture = pressed_texture
			button.size = pressed_size
			button.position = center - pressed_size / 2.0

		else:
			button.texture = ORIGINAL_KEY_TEXTURE
			button.size = KEY_BUTTON_SIZE
			button.position = original_position


func _ready() -> void:
	original_left_edge_color = lane_left_edge.default_color
	original_right_edge_color = lane_right_edge.default_color
	original_divider_1_color = lane_divider_1.default_color
	original_divider_2_color = lane_divider_2.default_color
	original_divider_3_color = lane_divider_3.default_color

	AudioManager.enter_gameplay()

	update_sparkle_intensity()
	update_aura_intensity()
	update_atmosphere_intensity()
	update_lane_edge_colors()

	# GAMEPLAY SETTINGS
	dark_overlay.visible = GameData.background_dim_enabled

	update_mobile_controls()
	cache_button_textures()
	setup_selected_song()
	_create_song_progress_ui()

	song_completed = false

	# Reset results tracking for a new play session.
	score = 0
	combo = 0
	max_combo = 0
	hold_tick_total = 0
	current_hold_score = 0
	game_finished = false

	if not $MusicPlayer.finished.is_connected(_on_music_player_finished):
		$MusicPlayer.finished.connect(_on_music_player_finished)

	for lane_name in ["Lane1", "Lane2", "Lane3", "Lane4"]:
		var lane = get_node(lane_name)
		original_colors[lane_name] = lane.color

	$NoteSpawnTimer.stop()
	$ScoreImage/AddedScore.visible = false
	$ComboLabel.visible = false
	$GameUI/JudgementImage.visible = false

	countdown_timer = 5.0
	countdown_finished = false
	song_position = 0.0
	chart_index = 0

	score_quality_total = 0.0
	score_judgment_count = 0

	perfect_count = 0
	great_count = 0
	good_count = 0
	miss_count = 0

	$ScoreImage/ScoreGauge.value = 100.0

	# Start with all buttons showing their original texture.
	update_combo_glow()

	$MusicPlayer.stop()

	# Initialize tutorial interface if tutorial mode is active.
	if GameData.tutorial_mode:
		$TutorialLayer/TutorialUI.visible = true
		countdown_finished = true
		print("NOCTURNE: Tutorial interface initialized.")
		show_tutorial_step()
	else:
		$TutorialLayer/TutorialUI.visible = false
	
	
	# Tutorial button animations.
	ButtonTween.add_button(
		$TutorialLayer/TutorialUI/TutorialCenter/TutorialPanel/TutorialMargin/TutorialContent/TutorialActions/ContinueButton
	)
	
	ButtonTween.add_button(
		$TutorialLayer/TutorialUI/TutorialCenter/TutorialPanel/TutorialMargin/TutorialContent/TutorialActions/SkipTutorialButton
	)


func _process(delta: float) -> void:
	# Update aura and sparkle animations only when gameplay is not paused.
	if not get_tree().paused:
		aura_time += delta

		var aura_material := $AuraOverlay.material as ShaderMaterial
		var sparkle_material := $SparkleOverlay.material as ShaderMaterial
		var atmosphere_material := atmosphere_overlay.material as ShaderMaterial

		if aura_material:
			aura_material.set_shader_parameter("aura_time", aura_time)

		if sparkle_material:
			sparkle_material.set_shader_parameter("effect_time", aura_time)

		if atmosphere_material:
			atmosphere_material.set_shader_parameter("effect_time", aura_time)

	if not countdown_finished:
		countdown_timer -= delta

		if countdown_timer <= 0.0:
			countdown_timer = 0.0
			countdown_finished = true
			song_position = 0.0
			$MusicPlayer.play()
			return

		song_position = -countdown_timer
		spawn_due_chart_notes()
		return

	if GameData.tutorial_mode and tutorial_practice_active:
		# Follow the actual Phantom music playback position.
		song_position = (
			$MusicPlayer.get_playback_position()
			+ AudioServer.get_time_since_last_mix()
			- AudioServer.get_output_latency()
			+ SONG_OFFSET
		)

		tutorial_practice_time = song_position

		spawn_due_chart_notes()

		# Check whether the current practice is finished.
		var practice_end_time: float = 0.0

		if tutorial_practice_type == "tap":
			practice_end_time = 8.5
		elif tutorial_practice_type == "hold":
			practice_end_time = 11.5

		if tutorial_practice_time >= practice_end_time:
			tutorial_practice_active = false

			if tutorial_practice_type == "tap":
				tutorial_step = 3
			elif tutorial_practice_type == "hold":
				tutorial_step = 4

			show_tutorial_step()
			$TutorialLayer/TutorialUI.visible = true

		return

	if not $MusicPlayer.playing:
		return

	song_position = (
		$MusicPlayer.get_playback_position()
		+ AudioServer.get_time_since_last_mix()
		- AudioServer.get_output_latency()
		+ SONG_OFFSET
	)

	_update_song_progress_ui()
	spawn_due_chart_notes()



func _create_song_progress_ui() -> void:
	# Detect mobile devices.
	var is_mobile: bool = (
		OS.has_feature("mobile")
		or OS.has_feature("android")
		or OS.has_feature("ios")
		or OS.has_feature("web_android")
		or OS.has_feature("web_ios")
	)

	# Responsive timer dimensions.
	var panel_width: float = 380.0
	var panel_height: float = 50.0
	var main_font_size: int = 13
	var total_font_size: int = 12
	var bar_height: float = 6.0

	if is_mobile:
		panel_width = 460.0
		panel_height = 60.0
		main_font_size = 17
		total_font_size = 14
		bar_height = 7.0

	# Create timer layer.
	progress_layer = CanvasLayer.new()
	progress_layer.name = "SongProgressLayer"
	progress_layer.layer = 20
	add_child(progress_layer)

	# Timer panel.
	var panel := PanelContainer.new()
	panel.name = "SongProgressPanel"
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.offset_left = -panel_width / 2.0
	panel.offset_top = 12.0
	panel.offset_right = panel_width / 2.0
	panel.offset_bottom = 12.0 + panel_height

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#10101C", 0.88)
	panel_style.border_color = Color("#B88A2B", 0.9)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(6)
	panel_style.content_margin_left = 10.0
	panel_style.content_margin_right = 10.0
	panel_style.content_margin_top = 5.0
	panel_style.content_margin_bottom = 5.0
	panel.add_theme_stylebox_override("panel", panel_style)

	progress_layer.add_child(panel)

	# Vertical layout.
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 3)
	panel.add_child(layout)

	# Timer labels.
	var time_row := HBoxContainer.new()
	time_row.add_theme_constant_override("separation", 5)
	layout.add_child(time_row)

	elapsed_time_label = Label.new()
	elapsed_time_label.text = "00:00"
	elapsed_time_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elapsed_time_label.add_theme_font_size_override("font_size", main_font_size)
	elapsed_time_label.add_theme_font_override("font", SONG_TIMER_FONT)
	elapsed_time_label.add_theme_color_override("font_color", Color("#F5F0E6"))
	time_row.add_child(elapsed_time_label)

	total_time_label = Label.new()
	total_time_label.text = " / 00:00 "
	total_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	total_time_label.add_theme_font_size_override("font_size", total_font_size)
	total_time_label.add_theme_font_override("font", SONG_TIMER_FONT)
	total_time_label.add_theme_color_override("font_color", Color("#D7B96D"))
	time_row.add_child(total_time_label)

	remaining_time_label = Label.new()
	remaining_time_label.text = "-00:00"
	remaining_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	remaining_time_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	remaining_time_label.add_theme_font_size_override("font_size", main_font_size)
	remaining_time_label.add_theme_font_override("font", SONG_TIMER_FONT)
	remaining_time_label.add_theme_color_override("font_color", Color("#F5F0E6"))
	time_row.add_child(remaining_time_label)

	# Progress bar.
	progress_bar = ProgressBar.new()
	progress_bar.custom_minimum_size = Vector2(0, bar_height)
	progress_bar.min_value = 0.0
	progress_bar.max_value = 1.0
	progress_bar.value = 0.0
	progress_bar.show_percentage = false

	var bar_background := StyleBoxFlat.new()
	bar_background.bg_color = Color("#34313A")
	bar_background.set_corner_radius_all(3)
	progress_bar.add_theme_stylebox_override("background", bar_background)

	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("#D6A832")
	bar_fill.set_corner_radius_all(3)
	progress_bar.add_theme_stylebox_override("fill", bar_fill)

	layout.add_child(progress_bar)

	# Get song duration.
	song_duration = 0.0

	if $MusicPlayer.stream != null:
		song_duration = $MusicPlayer.stream.get_length()

	progress_layer.visible = not GameData.tutorial_mode
	_update_song_progress_ui()



func _update_song_progress_ui() -> void:
	if progress_bar == null:
		return

	if GameData.tutorial_mode:
		progress_layer.visible = false
		return

	progress_layer.visible = true

	if $MusicPlayer.stream != null:
		song_duration = $MusicPlayer.stream.get_length()

	if song_duration <= 0.0:
		return

	var elapsed := clampf(song_position, 0.0, song_duration)
	var remaining := maxf(song_duration - elapsed, 0.0)

	progress_bar.max_value = song_duration
	progress_bar.value = elapsed
	elapsed_time_label.text = _format_song_time(elapsed)
	total_time_label.text = " / " + _format_song_time(song_duration) + " "
	remaining_time_label.text = "-" + _format_song_time(remaining)


func _format_song_time(time_seconds: float) -> String:
	var whole_seconds := maxi(0, int(floor(time_seconds)))
	var minutes: int = floori(whole_seconds / 60.0)
	var seconds := whole_seconds % 60
	return "%02d:%02d" % [minutes, seconds]


func spawn_due_chart_notes() -> void:
	while chart_index < song_chart.size():
		var chart_note = song_chart[chart_index]

		var hit_time: float = chart_note[0]
		var lane_number: int = chart_note[1]
		var note_type: String = chart_note[2]
		var hold_duration: float = chart_note[3]

		var spawn_time: float = hit_time - NOTE_TRAVEL_TIME

		if song_position < spawn_time:
			break

		if note_type == "hold":
			spawn_chart_hold_note(
				lane_number,
				hold_duration,
				hit_time
			)
		else:
			spawn_chart_tap_note(
				lane_number,
				hit_time
			)

		chart_index += 1


func _unhandled_input(event: InputEvent) -> void:
	if game_finished:
		return

	if event is InputEventKey and event.echo:
		return

	if event.is_action_pressed("lane_1"):
		if GameData.hit_sound_enabled:
			SoundManager.play("lane_click", -15.0)
		animate_key("DButton")

		if not try_hold_note("Lane1"):
			try_hit_note("Lane1")

		flash_lane("Lane1")

	elif event.is_action_pressed("lane_2"):
		if GameData.hit_sound_enabled:
			SoundManager.play("lane_click", -15.0)
		animate_key("FButton")

		if not try_hold_note("Lane2"):
			try_hit_note("Lane2")

		flash_lane("Lane2")

	elif event.is_action_pressed("lane_3"):
		if GameData.hit_sound_enabled:
			SoundManager.play("lane_click", -15.0)
		animate_key("JButton")

		if not try_hold_note("Lane3"):
			try_hit_note("Lane3")

		flash_lane("Lane3")

	elif event.is_action_pressed("lane_4"):
		if GameData.hit_sound_enabled:
			SoundManager.play("lane_click", -15.0)
		animate_key("KButton")

		if not try_hold_note("Lane4"):
			try_hit_note("Lane4")

		flash_lane("Lane4")

	if event.is_action_released("lane_1"):
		release_key("DButton")
		stop_hold_note("Lane1")

	elif event.is_action_released("lane_2"):
		release_key("FButton")
		stop_hold_note("Lane2")

	elif event.is_action_released("lane_3"):
		release_key("JButton")
		stop_hold_note("Lane3")

	elif event.is_action_released("lane_4"):
		release_key("KButton")
		stop_hold_note("Lane4")


func try_hit_note(lane_name: String) -> void:
	var notes = get_tree().get_nodes_in_group("notes")

	for note in notes:
		if not is_instance_valid(note):
			continue

		if note.is_in_group("hold_notes"):
			continue

		if note.lane_name != lane_name:
			continue

		var timing_error: float = abs(
			note.hit_time - get_song_position()
		)

		if timing_error > 0.140:
			continue

		var judgement: String

		if timing_error <= 0.045:
			judgement = "PERFECT"
		elif timing_error <= 0.090:
			judgement = "GREAT"
		else:
			judgement = "GOOD"

		show_judgement(judgement)
		update_score_gauge(judgement)

		# HIT SOUND SETTING
		if GameData.hit_sound_enabled:
			SoundManager.play("tap", -7)

		# HIT EFFECTS SETTING
		note.hit(GameData.hit_effects_enabled)

		var base_points: int

		match judgement:
			"PERFECT":
				base_points = PERFECT_SCORE
			"GREAT":
				base_points = GREAT_SCORE
			"GOOD":
				base_points = GOOD_SCORE

		combo += 1
		update_sparkle_intensity()
		update_aura_intensity()
		update_atmosphere_intensity()
		update_lane_edge_colors()
		
		max_combo = maxi(max_combo, combo)

		var points_earned: int = award_score(base_points)

		show_added_score(points_earned)
		update_combo_color()
		$ComboLabel.visible = true

		return


func try_hold_note(lane_name: String) -> bool:
	var hold_notes = get_tree().get_nodes_in_group("hold_notes")

	for hold_note in hold_notes:
		if not is_instance_valid(hold_note):
			continue

		if hold_note.lane_name != lane_name:
			continue

		if hold_note.hold_completed:
			continue

		var timing_error: float = 0.0

		if not hold_note.hold_started:
			var current_song_time: float = get_song_position()

			if current_song_time < hold_note.hit_time - 0.140:
				continue

			if current_song_time >= hold_note.hold_end_time:
				continue

			timing_error = abs(
				hold_note.hit_time - current_song_time
			)

		if hold_note.is_being_held:
			return true

		if not hold_note.judgment_assigned:
			if hold_note.hold_duration < hold_note.hold_duration_start:
				hold_note.hold_judgment = hold_note.get_press_judgment()
			elif timing_error <= 0.045:
				hold_note.hold_judgment = "PERFECT"
			elif timing_error <= 0.090:
				hold_note.hold_judgment = "GREAT"
			else:
				hold_note.hold_judgment = "GOOD"

			hold_note.judgment_assigned = true

		if hold_note.hold_judgment == "MISS":
			hold_note.missed.emit()
			hold_note.queue_free()
			return true

		current_hold_score = 0

		hold_note.start_hold()

		if GameData.hit_sound_enabled:
			SoundManager.play("tap", -5)

		return true

	return false


func stop_hold_note(lane_name: String) -> void:
	for hold_note in get_tree().get_nodes_in_group("hold_notes"):
		if hold_note.lane_name == lane_name:
			if hold_note.is_being_held:
				hold_note.stop_hold()
				return


func flash_lane(lane_name: String) -> void:
	var lane = get_node(lane_name)

	if lane_flash_tweens.has(lane_name):
		var old_tween = lane_flash_tweens[lane_name]

		if old_tween and old_tween.is_running():
			old_tween.kill()

	lane.scale = Vector2.ONE

	lane.color = original_colors[lane_name].lerp(
		Color("#E60012"),
		0.35
	)

	var tween = create_tween()
	lane_flash_tweens[lane_name] = tween

	tween.tween_property(
		lane,
		"color",
		original_colors[lane_name],
		0.18
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func spawn_random_note() -> void:
	var roll = randi_range(1, 100)

	if roll <= 25:
		spawn_hold_note()
	else:
		spawn_note()


func spawn_note() -> void:
	var lane_names = ["Lane1", "Lane2", "Lane3", "Lane4"]
	var lane_positions = [490, 590, 690, 790]

	var random_index = randi_range(0, 3)

	var note = NOTE_SCENE.instantiate()
	note.lane_name = lane_names[random_index]

	add_child(note)
	note.missed.connect(_on_note_missed)

	note.position = Vector2(
		lane_positions[random_index],
		120
	)


func spawn_hold_note() -> void:
	var lane_names = ["Lane1", "Lane2", "Lane3", "Lane4"]
	var lane_positions = [450, 550, 650, 750]

	var random_index = randi_range(0, 3)

	var hold_note = HOLD_NOTE_SCENE.instantiate()
	hold_note.lane_name = lane_names[random_index]
	hold_note.position = Vector2(
		lane_positions[random_index],
		120
	)

	add_child(hold_note)

	hold_note.missed.connect(_on_note_missed)
	hold_note.completed.connect(
		_on_hold_completed.bind(hold_note)
	)


func _on_note_missed() -> void:
	combo = 0
	$ComboLabel.visible = false
	
	update_sparkle_intensity()
	update_aura_intensity()
	update_atmosphere_intensity()
	update_lane_edge_colors()
	
	# Update pressed textures after combo resets.
	update_combo_glow()

	show_judgement("MISS")
	update_score_gauge("MISS")


func _on_hold_completed(completed_hold: Node) -> void:
	score += 100

	update_combo_color()

	show_judgement(completed_hold.hold_judgment)
	update_score_gauge(completed_hold.hold_judgment)

	$ScoreImage/ScoreLabel.text = "SCORE: " + str(score)
	$ScoreImage.update_score(score)
	$ScoreImage/ScoreLabel.scale = Vector2(1.05, 1.05)

	var score_tween = create_tween()

	score_tween.tween_property(
		$ScoreImage/ScoreLabel,
		"scale",
		Vector2(1, 1),
		0.15
	)

	$ComboLabel.scale = Vector2(1.3, 1.3)

	var combo_tween = create_tween()

	combo_tween.tween_property(
		$ComboLabel,
		"scale",
		Vector2(1, 1),
		0.15
	)

	$ComboLabel.visible = true


func show_judgement(judgement: String) -> void:
	var judgement_image = $GameUI/JudgementImage
	var label: Label = $GameUI/JudgementImage/JudgementLabel

	judgement_image.show_judgement(judgement)

	if judgement_colors.has(judgement):
		label.add_theme_color_override(
			"font_color",
			judgement_colors[judgement]
		)


func show_judgement_ui(judgement: String) -> void:
	$GameUI/JudgementImage.show_judgement(judgement)


func _on_judgment_zone_1_area_entered(area: Area2D) -> void:
	if not area.is_in_group("notes"):
		return

	if not notes_in_judgement_zone.has(area):
		notes_in_judgement_zone.append(area)


func _on_judgment_zone_1_area_exited(area: Area2D) -> void:
	if notes_in_judgement_zone.has(area):
		notes_in_judgement_zone.erase(area)


func spawn_chart_tap_note(
	lane_number: int,
	hit_time: float
) -> void:
	var lane_names := [
		"Lane1",
		"Lane2",
		"Lane3",
		"Lane4"
	]

	var lane_positions := [450.0, 550.0, 650.0, 750.0]

	if lane_number < 1 or lane_number > lane_names.size():
		push_warning("Invalid chart lane number: " + str(lane_number))
		return

	var index: int = lane_number - 1
	var note = NOTE_SCENE.instantiate()

	note.lane_name = lane_names[index]
	note.fall_speed = NOTE_SPEED
	note.hit_time = hit_time
	note.song_clock = self
	note.clock_assigned = true
	note.position = Vector2(
		lane_positions[index],
		NOTE_SPAWN_Y
	)

	note.missed.connect(_on_note_missed)

	add_child(note)


func spawn_chart_hold_note(
	lane_number: int,
	duration: float,
	hit_time: float
) -> void:
	var lane_names = ["Lane1", "Lane2", "Lane3", "Lane4"]
	var lane_positions = [450, 550, 650, 750]

	if lane_number < 1 or lane_number > lane_names.size():
		push_warning("Invalid hold chart lane number: " + str(lane_number))
		return

	var index = lane_number - 1
	var hold_note = HOLD_NOTE_SCENE.instantiate()

	hold_note.lane_name = lane_names[index]
	hold_note.fall_speed = NOTE_SPEED
	hold_note.hold_duration = duration
	hold_note.pixels_per_second = NOTE_SPEED

	hold_note.hit_time = hit_time
	hold_note.song_clock = self
	hold_note.clock_assigned = true

	hold_note.hold_tick.connect(_on_hold_tick)

	hold_note.position = Vector2(
		lane_positions[index],
		NOTE_SPAWN_Y
	)

	add_child(hold_note)

	hold_note.missed.connect(_on_note_missed)
	hold_note.completed.connect(
		_on_hold_completed.bind(hold_note)
	)


func _on_hold_tick() -> void:
	var base_tick_score: int = 25

	combo += 1
	update_sparkle_intensity()
	update_aura_intensity()
	update_atmosphere_intensity()
	update_lane_edge_colors()
	
	max_combo = maxi(max_combo, combo)

	var tick_score: int = roundi(
		base_tick_score * get_combo_multiplier()
	)

	score += tick_score
	current_hold_score += tick_score
	hold_tick_total += tick_score

	$ScoreImage/ScoreLabel.text = "SCORE: " + str(score)
	$ScoreImage.update_score(score)

	update_combo_color()
	$ComboLabel.visible = true

	if GameData.hit_sound_enabled:
		SoundManager.play("hold_tick", -12.0)

	$ScoreImage/AddedScore.text = "+" + str(current_hold_score)
	$ScoreImage/AddedScore.visible = true
	$ScoreImage/AddedScore.modulate.a = 1.0


var added_score_tween: Tween
var added_score_start_position: Vector2


func show_added_score(points: int) -> void:
	var label: Label = $ScoreImage/AddedScore

	if added_score_start_position == Vector2.ZERO:
		added_score_start_position = label.position

	if added_score_tween and added_score_tween.is_running():
		added_score_tween.kill()

	label.position = added_score_start_position
	label.text = "+" + str(points)
	label.visible = true
	label.modulate.a = 1.0
	label.scale = Vector2(0.5, 0.5)

	added_score_tween = create_tween()
	added_score_tween.set_parallel(true)

	added_score_tween.tween_property(
		label, "scale", Vector2(1.2, 1.2), 0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	added_score_tween.tween_property(
		label,
		"position:y",
		added_score_start_position.y - 35,
		0.45
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	added_score_tween.tween_property(
		label, "modulate:a", 0.0, 0.45
	).set_delay(0.12)

	added_score_tween.set_parallel(false)

	added_score_tween.tween_callback(func():
		label.visible = false
	)


func get_song_position() -> float:
	return song_position


func get_combo_multiplier() -> float:
	if combo >= 100:
		return 1.5
	elif combo >= 50:
		return 1.3
	elif combo >= 25:
		return 1.2
	elif combo >= 10:
		return 1.1
	else:
		return 1.0


func update_combo_color() -> void:
	var combo_color: Color

	if combo >= 100:
		combo_color = Color("#FFD60A")
	elif combo >= 50:
		combo_color = Color("#FF0000")
	elif combo >= 25:
		combo_color = Color("#FF2D75")
	elif combo >= 10:
		combo_color = Color("#00D9FF")
	else:
		combo_color = Color("#FFFFFF")

	$ComboLabel.add_theme_color_override(
		"font_color",
		combo_color
	)

	$ComboLabel.text = "COMBO: " + str(combo)

	# Update pressed button textures whenever combo changes.
	update_combo_glow()


func update_score_gauge(judgment: String) -> void:
	var score_gauge: TextureProgressBar = $ScoreImage/ScoreGauge
	var quality: float = 0.0

	match judgment:
		"PERFECT":
			quality = 1.0
			perfect_count += 1

		"GREAT":
			quality = 0.9
			great_count += 1

		"GOOD":
			quality = 0.6
			good_count += 1

		"MISS":
			quality = 0.0
			miss_count += 1

		_:
			return

	score_quality_total += quality
	score_judgment_count += 1

	score_gauge.value = (
		score_quality_total
		/ score_judgment_count
	) * 100.0


func award_score(base_points: int) -> int:
	var multiplier: float = get_combo_multiplier()

	var points_earned: int = roundi(
		base_points * multiplier
	)

	score += points_earned

	$ScoreImage/ScoreLabel.text = "SCORE: " + str(score)
	$ScoreImage.update_score(score)

	return points_earned


# BUTTON PRESS ANIMATION
func animate_key(key_name: String) -> void:
	var button := get_node_or_null(
		"GameUI/" + key_name
	) as TextureRect

	if button == null:
		return

	pressed_buttons[key_name] = true
	update_combo_glow()

	# Turn the KeyLabel gold when pressed.
	var key_label := button.get_node_or_null(
		"KeyLabel"
	) as Label

	if key_label != null:
		key_label.add_theme_color_override(
			"font_color",
			KEY_PRESSED_COLOR
		)

	if key_tweens.has(key_name):
		var old_tween: Tween = key_tweens[key_name]

		if old_tween and old_tween.is_running():
			old_tween.kill()

	var original_position: Vector2 = original_button_positions.get(
		key_name,
		button.position
	)

	var center: Vector2 = original_position + KEY_BUTTON_SIZE / 2.0
	var base_size: Vector2 = get_combo_glow_size()

	var base_position: Vector2 = center - base_size / 2.0

	# Shrink the button by 8%.
	var pressed_size: Vector2 = base_size * Vector2(0.92, 0.92)
	var pressed_position: Vector2 = center - pressed_size / 2.0

	button.size = base_size
	button.position = base_position

	var tween := create_tween()
	key_tweens[key_name] = tween

	# Shrink when pressed.
	tween.set_parallel(true)

	tween.tween_property(
		button,
		"size",
		pressed_size,
		0.06
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		button,
		"position",
		pressed_position,
		0.06
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Return to normal glow size.
	tween.set_parallel(false)

	tween.tween_property(
		button,
		"size",
		base_size,
		0.10
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tween.parallel().tween_property(
		button,
		"position",
		base_position,
		0.10
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# BUTTON RELEASE
func release_key(key_name: String) -> void:
	var button := get_node_or_null(
		"GameUI/" + key_name
	) as TextureRect

	if button == null:
		return

	pressed_buttons[key_name] = false

	# Stop the press animation if it is still running.
	if key_tweens.has(key_name):
		var old_tween: Tween = key_tweens[key_name]

		if old_tween and old_tween.is_running():
			old_tween.kill()

	var original_position: Vector2 = original_button_positions.get(
		key_name,
		button.position
	)

	# Keep the glow texture while shrinking.
	var tween := create_tween()
	key_tweens[key_name] = tween

	tween.set_parallel(true)

	tween.tween_property(
		button,
		"size",
		KEY_BUTTON_SIZE,
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)

	tween.tween_property(
		button,
		"position",
		original_position,
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)

	# Switch back to the original PNG and label color after shrinking.
	tween.set_parallel(false)

	tween.tween_callback(func():
		if not pressed_buttons.get(key_name, false):
			button.texture = ORIGINAL_KEY_TEXTURE

			var key_label := button.get_node_or_null(
				"KeyLabel"
			) as Label

			if key_label != null:
				key_label.remove_theme_color_override("font_color")
	)


func _on_music_player_finished() -> void:
	if GameData.tutorial_mode:
		return

	finish_game()



func finish_game() -> void:
	if game_finished:
		return

	game_finished = true
	song_completed = true

	# Hide the song timer before displaying Stage Cleared.
	if progress_layer != null:
		progress_layer.visible = false

	$NoteSpawnTimer.stop()

	# End gameplay and resume the menu BGM.
	AudioManager.exit_gameplay()

	GameData.result_score = score

	GameData.result_accuracy = 0.0

	if score_judgment_count > 0:
		GameData.result_accuracy = (
			float(score_quality_total)
			/ float(score_judgment_count)
		) * 100.0

	GameData.result_max_combo = max_combo
	GameData.result_perfect_count = perfect_count
	GameData.result_great_count = great_count
	GameData.result_good_count = good_count
	GameData.result_miss_count = miss_count

	GameData.result_song_id = GameData.selected_song_id
	GameData.result_difficulty = GameData.selected_difficulty

	# Save completed song record.
	SaveManager.record_completed_song(
		GameData.result_song_id,
		GameData.result_difficulty,
		GameData.result_score,
		GameData.result_accuracy,
		GameData.result_max_combo
	)

	show_song_clear_popup()



func show_song_clear_popup() -> void:
	var overlay := ColorRect.new()
	overlay.name = "SongClearOverlay"

	overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	overlay.color = Color("#0A0E27")
	overlay.color.a = 0.88
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 100

	add_child(overlay)

	var title := Label.new()
	title.name = "ClearText"
	title.text = "STAGE CLEARED!"

	title.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	title.add_theme_font_size_override(
		"font_size",
		68
	)

	title.add_theme_color_override(
		"font_color",
		Color("#FFFFFF")
	)

	title.add_theme_color_override(
		"font_outline_color",
		Color("#FF0000")
	)

	title.add_theme_constant_override(
		"outline_size",
		5
	)

	overlay.add_child(title)

	overlay.modulate.a = 0.0

	var tween := create_tween()

	tween.tween_property(
		overlay,
		"modulate:a",
		1.0,
		0.3
	)

	overlay.gui_input.connect(
		_on_song_clear_clicked
	)


func _on_song_clear_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			get_tree().change_scene_to_file(
				"res://scenes/results.tscn"
			)

	elif event is InputEventScreenTouch:
		if event.pressed:
			get_tree().change_scene_to_file(
				"res://scenes/results.tscn"
			)

func show_tutorial_step() -> void:
	var tutorial_title = $TutorialLayer/TutorialUI/TutorialCenter/TutorialPanel/TutorialMargin/TutorialContent/TutorialTitle
	var tutorial_description = $TutorialLayer/TutorialUI/TutorialCenter/TutorialPanel/TutorialMargin/TutorialContent/TutorialDescription

	match tutorial_step:
		0:
			tutorial_title.text = "WELCOME TO NOCTURNE"
			tutorial_description.text = "Welcome to NOCTURNE! This tutorial will teach you the basics of rhythm gameplay. Get ready to master the four lanes and hit every note!"

		1:
			tutorial_title.text = "MEET THE FOUR LANES"
			tutorial_description.text = "NOCTURNE has four lanes. On PC, press D, F, J, and K to hit notes in lanes 1, 2, 3, and 4. On mobile, simply tap the corresponding lane on your screen."

		2:
			tutorial_title.text = "HIT THE TAP NOTES"
			tutorial_description.text = "Tap notes are the basic notes in NOCTURNE. When a note reaches the judgment line, press the matching lane key or tap the lane on mobile. Try to hit it as accurately as possible!"

		3:
			tutorial_title.text = "MASTER THE HOLD NOTES"
			tutorial_description.text = "Hold notes require you to press and hold the matching lane key or touch the lane when the note reaches the judgment line. Keep holding until the note ends. Releasing too early will affect your performance!"

		4:
			tutorial_title.text = "TUTORIAL COMPLETED!"
			tutorial_description.text = "You're ready to enter the world of NOCTURNE! Remember to watch the notes, follow the rhythm, and aim for Perfect judgments. Good luck!"


func start_tutorial_practice(practice_type: String) -> void:
	tutorial_practice_active = true
	tutorial_practice_type = practice_type
	tutorial_practice_time = 0.0
	
	$MusicPlayer.play(0.0)

	song_position = 0.0
	chart_index = 0

	# TAP NOTE PRACTICE
	if practice_type == "tap":
		song_chart = [
			[2.0, 1, "tap", 0.0],
			[3.2, 2, "tap", 0.0],
			[4.4, 3, "tap", 0.0],
			[5.6, 4, "tap", 0.0],
			[6.8, 1, "tap", 0.0]
		]

	# HOLD NOTE PRACTICE
	elif practice_type == "hold":
		song_chart = [
			[2.0, 1, "hold", 1.5],
			[5.0, 3, "hold", 2.0],
			[8.5, 2, "hold", 1.5]
		]

	print("NOCTURNE: Started tutorial practice - ", practice_type)
	$TutorialLayer/TutorialUI.visible = false

func _on_continue_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)

	match tutorial_step:
		0:
			tutorial_step = 1
			show_tutorial_step()

		1:
			tutorial_step = 2
			show_tutorial_step()

		2:
			start_tutorial_practice("tap")

		3:
			start_tutorial_practice("hold")

		4:
			SaveManager.complete_tutorial()
			GameData.tutorial_mode = false
			AudioManager.exit_gameplay()

			TransitionManager.change_scene_with_transition(
				"res://scenes/HubMenu.tscn"
			)


func _on_skip_tutorial_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)

	tutorial_practice_active = false
	$MusicPlayer.stop()

	SaveManager.complete_tutorial()
	GameData.tutorial_mode = false
	AudioManager.exit_gameplay()
	
	TransitionManager.change_scene_with_transition(
		"res://scenes/HubMenu.tscn"
	)
