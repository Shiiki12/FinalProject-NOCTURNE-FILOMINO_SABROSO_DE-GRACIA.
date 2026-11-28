
extends Control

@onready var song_list: GridContainer = $ScrollContainer/GalleryMargin/SongList
@onready var records_overlay: ColorRect = $RecordsOverlay
@onready var back_button: Button = $TopBar/BackButton

var song_title: Label

var total_plays_value: Label
var highest_score_value: Label
var best_accuracy_value: Label
var max_combo_value: Label
var best_rank_value: Label

var easy_button: Button
var normal_button: Button
var hard_button: Button

var current_song_id: String = ""
var current_difficulty: String = "EASY"


func _ready() -> void:
	records_overlay.hide()
	
		# Resume menu BGM when Records opens.
	AudioManager.resume_menu_bgm()
	

	# Find popup labels.
	song_title = find_child("SongTitle", true, false) as Label

	total_plays_value = find_child("TotalPlaysValue", true, false) as Label
	highest_score_value = find_child("HighestScoreValue", true, false) as Label
	best_accuracy_value = find_child("BestAccuracyValue", true, false) as Label
	max_combo_value = find_child("MaxComboValue", true, false) as Label
	best_rank_value = find_child("BestRankValue", true, false) as Label

	# Find difficulty buttons.
	easy_button = find_child("EasyButton", true, false) as Button
	normal_button = find_child("NormalButton", true, false) as Button
	hard_button = find_child("HardButton", true, false) as Button

	# Register difficulty button tweens.
	ButtonTween.add_button(easy_button)
	ButtonTween.add_button(normal_button)
	ButtonTween.add_button(hard_button)

	# Register CloseButton tween.
	var close_button: Button = find_child("CloseButton", true, false) as Button
	ButtonTween.add_button(close_button)

	# Register BackButton tween.
	ButtonTween.add_control(back_button)

	update_unlocked_songs()
	connect_song_artwork()


func get_song_id_from_artwork(artwork: TextureRect) -> String:
	var node_name: String = artwork.name

	node_name = node_name.trim_suffix("Artwork")
	node_name = node_name.trim_suffix("ArtWork")

	return node_name.to_snake_case().to_lower()


func update_unlocked_songs() -> void:
	for artwork in song_list.get_children():
		if not artwork is TextureRect:
			continue

		artwork.hide()

		var song_id: String = get_song_id_from_artwork(artwork)

		if not GameData.SONGS.has(song_id):
			push_warning("Song ID not found: " + song_id)
			continue

		var song_data: Dictionary = GameData.SONGS[song_id]
		artwork.visible = song_data.get("unlocked", false)


func connect_song_artwork() -> void:
	for artwork in song_list.get_children():
		if not artwork is TextureRect:
			continue

		var song_id: String = get_song_id_from_artwork(artwork)

		if not GameData.SONGS.has(song_id):
			continue

		artwork.mouse_filter = Control.MOUSE_FILTER_STOP

		# Register hover and press animations.
		ButtonTween.add_control(
			artwork,
			1.06, # Hover scale
			0.96, # Press scale
			0.12  # Animation duration
		)

		var callback := _on_song_artwork_gui_input.bind(artwork, song_id)

		if not artwork.gui_input.is_connected(callback):
			artwork.gui_input.connect(callback)


func _on_song_artwork_gui_input(
	event: InputEvent,
	artwork: TextureRect,
	song_id: String
) -> void:
	if not artwork.visible:
		return

	var clicked: bool = false

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			clicked = true

	elif event is InputEventScreenTouch:
		if event.pressed:
			clicked = true

	if clicked:
		open_song_records(song_id)
		artwork.accept_event()


func open_song_records(song_id: String) -> void:
	current_song_id = song_id

	var song_data: Dictionary = GameData.SONGS[song_id]
	song_title.text = str(song_data.get("title", song_id))

	records_overlay.show()

	# Play the selected song while the overlay is open.
	play_song_preview(song_id)

	# Easy is selected whenever a song is opened.
	select_difficulty("EASY")


func select_difficulty(difficulty: String) -> void:
	current_difficulty = difficulty
	SoundManager.play("menu_select", -15.0)

	# Update selected button scaling.
	ButtonTween.set_button_selected(
		easy_button,
		current_difficulty == "EASY"
	)

	ButtonTween.set_button_selected(
		normal_button,
		current_difficulty == "NORMAL"
	)

	ButtonTween.set_button_selected(
		hard_button,
		current_difficulty == "HARD"
	)

	update_difficulty_focus()
	update_statistics()


func update_difficulty_focus() -> void:
	easy_button.release_focus()
	normal_button.release_focus()
	hard_button.release_focus()

	match current_difficulty:
		"EASY":
			easy_button.grab_focus()
		"NORMAL":
			normal_button.grab_focus()
		"HARD":
			hard_button.grab_focus()


func update_statistics() -> void:
	if current_song_id.is_empty():
		return

	var record: Dictionary = SaveManager.get_song_record(
		current_song_id,
		current_difficulty
	)

	total_plays_value.text = str(record.get("total_plays", 0))
	highest_score_value.text = str(record.get("highest_score", 0))
	best_accuracy_value.text = "%.2f%%" % float(record.get("best_accuracy", 0.0))
	max_combo_value.text = str(record.get("max_combo", 0))
	best_rank_value.text = str(record.get("best_rank", "NO RECORD"))


func _on_close_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	records_overlay.hide()

	# Stop song preview and resume menu BGM.
	AudioManager.stop_preview()
	AudioManager.resume_menu_bgm()

	current_song_id = ""

	# Clear selected button states.
	ButtonTween.set_button_selected(easy_button, false)
	ButtonTween.set_button_selected(normal_button, false)
	ButtonTween.set_button_selected(hard_button, false)

	easy_button.release_focus()
	normal_button.release_focus()
	hard_button.release_focus()


func _on_easy_button_pressed() -> void:
	select_difficulty("EASY")


func _on_normal_button_pressed() -> void:
	select_difficulty("NORMAL")


func _on_hard_button_pressed() -> void:
	select_difficulty("HARD")


func _on_back_button_pressed() -> void:
	SoundManager.play("back", -10.0)

	var previous_scene: String = GameData.previous_scene_path

	if previous_scene == "":
		previous_scene = "res://scenes/main_menu.tscn"

	# Restore the song preview when returning to Song Select.
	if previous_scene == "res://scenes/song_select.tscn":
		AudioManager.pause_menu_bgm()
		AudioManager.resume_preview()

	TransitionManager.change_scene_with_transition(previous_scene)

func play_song_preview(song_id: String) -> void:
	var song_data: Dictionary = GameData.SONGS[song_id]
	var audio_path: String = str(song_data.get("audio", ""))

	if audio_path.is_empty():
		return

	var audio_stream: AudioStream = load(audio_path) as AudioStream

	if audio_stream != null:
		AudioManager.play_preview(audio_stream, 20.0)
