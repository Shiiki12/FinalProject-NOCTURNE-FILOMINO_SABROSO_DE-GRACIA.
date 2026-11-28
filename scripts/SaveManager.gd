
extends Node

const SAVE_PATH = "user://nocturne_save.cfg"
var tutorial_completed: bool = false

func _ready() -> void:
	load_game()


# ORIGINAL FREE SONGS.
var unlocked_songs: Array[String] = [
	"phantom",
	"midnight",
	"ascension"
]

var high_scores: Dictionary = {}

# RECORDS: SONG ID -> DIFFICULTY -> STATISTICS
var song_records: Dictionary = {}


# CREATE A DEFAULT RECORD.
func get_default_record() -> Dictionary:
	return {
		"total_plays": 0,
		"highest_score": 0,
		"best_accuracy": 0.0,
		"max_combo": 0,
		"best_rank": "NO RECORD"
	}


# SAVE A COMPLETED SONG.
func record_completed_song(
	song_id: String,
	difficulty: String,
	final_score: int,
	final_accuracy: float,
	final_max_combo: int
) -> void:

	if song_id.is_empty() or difficulty.is_empty():
		push_warning("Cannot save record: Missing song ID or difficulty.")
		return

	difficulty = difficulty.to_upper()

	# Create the song entry if it doesn't exist.
	if not song_records.has(song_id):
		song_records[song_id] = {}

	# Create the difficulty entry if it doesn't exist.
	if not song_records[song_id].has(difficulty):
		song_records[song_id][difficulty] = get_default_record()

	var record: Dictionary = song_records[song_id][difficulty]

	# Every completed run counts once.
	record["total_plays"] = int(record.get("total_plays", 0)) + 1

	# Update highest score.
	record["highest_score"] = maxi(
		int(record.get("highest_score", 0)),
		final_score
	)

	# Update best accuracy.
	record["best_accuracy"] = maxf(
		float(record.get("best_accuracy", 0.0)),
		final_accuracy
	)

	# Update maximum combo.
	record["max_combo"] = maxi(
		int(record.get("max_combo", 0)),
		final_max_combo
	)

	# Calculate the rank of this completed run.
	var new_rank: String = get_rank_from_accuracy(final_accuracy)
	var previous_rank: String = str(record.get("best_rank", "NO RECORD"))

	if is_better_rank(new_rank, previous_rank):
		record["best_rank"] = new_rank

	song_records[song_id][difficulty] = record

	# Save records immediately.
	save_game()

	print("========== RECORD SAVED ==========")
	print("SONG: ", song_id)
	print("DIFFICULTY: ", difficulty)
	print("TOTAL PLAYS: ", record["total_plays"])
	print("HIGHEST SCORE: ", record["highest_score"])
	print("BEST ACCURACY: ", record["best_accuracy"])
	print("MAX COMBO: ", record["max_combo"])
	print("BEST RANK: ", record["best_rank"])
	print("==================================")


# GET A SONG'S RECORD FOR A SPECIFIC DIFFICULTY.
func get_song_record(song_id: String, difficulty: String) -> Dictionary:

	difficulty = difficulty.to_upper()

	if not song_records.has(song_id):
		return get_default_record()

	var song_data: Dictionary = song_records[song_id]

	if not song_data.has(difficulty):
		return get_default_record()

	return song_data[difficulty].duplicate(true)


# CALCULATE RANK.
func get_rank_from_accuracy(accuracy: float) -> String:
	if accuracy >= 95.0:
		return "S"
	elif accuracy >= 85.0:
		return "A"
	elif accuracy >= 70.0:
		return "B"
	else:
		return "C"


# CHECK WHETHER THE NEW RANK IS BETTER.
func is_better_rank(new_rank: String, previous_rank: String) -> bool:

	var rank_values: Dictionary = {
		"S": 4,
		"A": 3,
		"B": 2,
		"C": 1
	}

	if previous_rank == "NO RECORD":
		return true

	return int(rank_values.get(new_rank, 0)) > int(
		rank_values.get(previous_rank, 0)
	)


# SAVE GAME.
func save_game() -> void:
	var config := ConfigFile.new()

	# Preserve existing save data when updating the file.
	config.load(SAVE_PATH)

	# Save player information.
	config.set_value("player", "name", GameData.player_name)
	config.set_value("player", "echo", GameData.echo)

	# Collect all currently unlocked songs.
	unlocked_songs.clear()

	for song_id in GameData.SONGS.keys():
		var song: Dictionary = GameData.SONGS[song_id]

		if bool(song.get("unlocked", false)):
			unlocked_songs.append(str(song_id))

	# Save game progress.
	config.set_value("progress", "unlocked_songs", unlocked_songs)
	config.set_value("progress", "high_scores", high_scores)

	# Save Records.
	config.set_value("progress", "song_records", song_records)
	
	# Save tutorial completion.
	config.set_value(
	"progress",
	"tutorial_completed",
	tutorial_completed
	)

	# Save settings.
	save_settings_to_config(config)

	# Save file.
	var error := config.save(SAVE_PATH)

	if error == OK:
		print("========== SAVE DEBUG ==========")
		print("NOCTURNE progress and settings saved!")
		print("Saved player: ", GameData.player_name)
		print("Saved ECHO: ", GameData.echo)
		print("Unlocked songs: ", unlocked_songs)
		print("Records saved: ", song_records.size())
		print("================================")
	else:
		push_error("Failed to save NOCTURNE progress: " + str(error))


# LOAD GAME.
func load_game() -> void:
	var config := ConfigFile.new()

	var error := config.load(SAVE_PATH)

	if error != OK:
		print("No save file found. Starting a new game.")
		return

	# Load player information.
	GameData.player_name = str(
		config.get_value("player", "name", GameData.player_name)
	)

	GameData.echo = int(
		config.get_value("player", "echo", GameData.echo)
	)

	# Load unlocked songs.
	
	# Load tutorial completion.
	tutorial_completed = bool(
		config.get_value(
			"progress",
			"tutorial_completed",
			false
		)
	)
	
	var saved_unlocked: Array = config.get_value(
		"progress",
		"unlocked_songs",
		["phantom", "midnight", "ascension"]
	)

	unlocked_songs.clear()

	# Always keep the original free songs unlocked.
	var free_songs: Array[String] = [
		"phantom",
		"midnight",
		"ascension"
	]

	for song_id in free_songs:
		if GameData.SONGS.has(song_id):
			GameData.SONGS[song_id]["unlocked"] = true
			unlocked_songs.append(song_id)

	# Restore purchased songs.
	for saved_song_id in saved_unlocked:
		var song_id: String = str(saved_song_id)

		if GameData.SONGS.has(song_id):
			GameData.SONGS[song_id]["unlocked"] = true

			if not unlocked_songs.has(song_id):
				unlocked_songs.append(song_id)

	# Lock any songs that haven't been purchased.
	for song_id in GameData.SONGS.keys():
		if not unlocked_songs.has(str(song_id)):
			GameData.SONGS[song_id]["unlocked"] = false

	# Load high scores.
	high_scores = config.get_value(
		"progress",
		"high_scores",
		{}
	)

	# Load Records.
	var saved_records: Variant = config.get_value(
		"progress",
		"song_records",
		{}
	)

	if saved_records is Dictionary:
		song_records = saved_records
	else:
		song_records = {}

	# Load player settings.
	load_settings_from_config(config)

	print("========== LOAD DEBUG ==========")
	print("NOCTURNE progress and settings loaded!")
	print("Loaded player: ", GameData.player_name)
	print("Loaded ECHO: ", GameData.echo)
	print("Unlocked songs: ", unlocked_songs)
	print("Records loaded: ", song_records.size())
	print("================================")


# SETTINGS SAVE.

func save_settings_to_config(config: ConfigFile) -> void:
	# Audio volumes.
	save_audio_bus(config, "Master")
	save_audio_bus(config, "Music")
	save_audio_bus(config, "SFX")
	save_audio_bus(config, "HitSound")

	# Audio offset.
	config.set_value(
		"settings",
		"audio_offset_ms",
		AudioManager.audio_offset_ms
	)

	# Gameplay settings.
	config.set_value(
		"settings",
		"hit_sound_enabled",
		GameData.hit_sound_enabled
	)

	config.set_value(
		"settings",
		"background_dim_enabled",
		GameData.background_dim_enabled
	)

	config.set_value(
		"settings",
		"hit_effects_enabled",
		GameData.hit_effects_enabled
	)

	# Display settings.
	config.set_value(
		"settings",
		"vsync_enabled",
		DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	)

	config.set_value(
		"settings",
		"fps_display_enabled",
		GameData.fps_display_enabled
	)

	# Fullscreen is PC only.
	if OS.has_feature("pc"):
		config.set_value(
			"settings",
			"fullscreen_enabled",
			DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		)


func save_audio_bus(config: ConfigFile, bus_name: String) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Audio bus not found: " + bus_name)
		return

	config.set_value(
		"settings",
		"volume_" + bus_name,
		AudioServer.get_bus_volume_linear(bus_index)
	)


# SETTINGS LOAD.

func load_settings_from_config(config: ConfigFile) -> void:
	# Audio volumes.
	load_audio_bus(config, "Master")
	load_audio_bus(config, "Music")
	load_audio_bus(config, "SFX")
	load_audio_bus(config, "HitSound")

	# Audio offset.
	AudioManager.audio_offset_ms = float(
		config.get_value(
			"settings",
			"audio_offset_ms",
			AudioManager.audio_offset_ms
		)
	)

	# Gameplay settings.
	GameData.hit_sound_enabled = bool(
		config.get_value(
			"settings",
			"hit_sound_enabled",
			GameData.hit_sound_enabled
		)
	)

	GameData.background_dim_enabled = bool(
		config.get_value(
			"settings",
			"background_dim_enabled",
			GameData.background_dim_enabled
		)
	)

	GameData.hit_effects_enabled = bool(
		config.get_value(
			"settings",
			"hit_effects_enabled",
			GameData.hit_effects_enabled
		)
	)

	# VSync (PC + Mobile).
	var vsync_enabled: bool = bool(
		config.get_value(
			"settings",
			"vsync_enabled",
			true
		)
	)

	if vsync_enabled:
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED
		)
	else:
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_DISABLED
		)

	# FPS Display.
	GameData.fps_display_enabled = bool(
		config.get_value(
			"settings",
			"fps_display_enabled",
			GameData.fps_display_enabled
		)
	)

	# Fullscreen (PC only).
	if OS.has_feature("pc"):
		var fullscreen_enabled: bool = bool(
			config.get_value(
				"settings",
				"fullscreen_enabled",
				false
			)
		)

		if fullscreen_enabled:
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_FULLSCREEN
			)
		else:
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_WINDOWED
			)


func load_audio_bus(config: ConfigFile, bus_name: String) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Audio bus not found: " + bus_name)
		return

	var default_volume := AudioServer.get_bus_volume_linear(bus_index)

	var saved_volume: float = float(
		config.get_value(
			"settings",
			"volume_" + bus_name,
			default_volume
		)
	)

	AudioServer.set_bus_volume_linear(
		bus_index,
		clampf(saved_volume, 0.0, 1.0)
	)


# TESTING FUNCTIONS.

func reset_song_purchase_for_testing(song_id: String) -> void:
	if not GameData.SONGS.has(song_id):
		return

	if not bool(GameData.SONGS[song_id].get("unlocked", false)):
		print("Song is already locked.")
		return

	# Refund the purchase price.
	var refund: int = int(GameData.SONGS[song_id].get("price", 0))
	GameData.echo += refund

	# Lock the song again.
	GameData.SONGS[song_id]["unlocked"] = false

	# Save changes.
	save_game()

	print("Purchase reset: ", song_id)
	print("Refunded ECHO: ", refund)
	print("Current ECHO: ", GameData.echo)


func relock_song_for_testing(song_id: String) -> void:
	if not GameData.SONGS.has(song_id):
		return

	# Lock the song again.
	GameData.SONGS[song_id]["unlocked"] = false

	# Remove it from saved unlocked songs.
	unlocked_songs.erase(song_id)

	# Save the updated progress.
	save_game()

	print("SONG RESET: ", song_id)
	print("UNLOCKED: ", GameData.SONGS[song_id]["unlocked"])


# MARK TUTORIAL AS COMPLETED.
func complete_tutorial() -> void:
	tutorial_completed = true
	save_game()

	print("========== TUTORIAL ==========")
	print("Tutorial completed and saved!")
	print("==============================")
