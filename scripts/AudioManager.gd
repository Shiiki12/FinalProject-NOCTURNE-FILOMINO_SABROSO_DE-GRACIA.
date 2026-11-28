
extends Node

var audio_offset_ms: float = 0.0

# SONG PREVIEW SYSTEM (SHOP / SONG SELECTION)
var preview_duration: float = 20.0
var preview_timer: Timer
var music_player: AudioStreamPlayer
var preview_paused: bool = false


# MENU BGM SYSTEM
var menu_bgm_player: AudioStreamPlayer
var menu_bgm_started: bool = false
var menu_bgm_paused: bool = false
var gameplay_active: bool = false

# MENU BGM VOLUME
var menu_bgm_volume_db: float = -8.0


func _ready() -> void:
	# SONG PREVIEW PLAYER
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Music"
	add_child(music_player)

	# PREVIEW TIMER
	preview_timer = Timer.new()
	preview_timer.name = "PreviewTimer"
	preview_timer.one_shot = true
	add_child(preview_timer)

	preview_timer.timeout.connect(_on_preview_timer_timeout)

	# MENU BGM PLAYER
	menu_bgm_player = AudioStreamPlayer.new()
	menu_bgm_player.name = "MenuBGMPlayer"
	menu_bgm_player.bus = "Music"
	menu_bgm_player.volume_db = menu_bgm_volume_db
	add_child(menu_bgm_player)

	menu_bgm_player.finished.connect(_on_menu_bgm_finished)


# ==========================================
# MENU BGM FUNCTIONS
# ==========================================

func set_menu_bgm_volume(volume_db: float) -> void:
	menu_bgm_volume_db = volume_db
	menu_bgm_player.volume_db = volume_db


func play_menu_bgm(song: AudioStream) -> void:
	if gameplay_active:
		return

	if song == null:
		return

	if menu_bgm_started and menu_bgm_player.stream == song:
		return

	menu_bgm_player.stop()
	menu_bgm_player.stream = song
	menu_bgm_player.stream_paused = false
	menu_bgm_player.play()

	menu_bgm_started = true
	menu_bgm_paused = false


func pause_menu_bgm() -> void:
	if menu_bgm_started and not menu_bgm_paused:
		menu_bgm_player.stream_paused = true
		menu_bgm_paused = true


func resume_menu_bgm() -> void:
	if gameplay_active:
		return

	if menu_bgm_started:
		menu_bgm_player.stream_paused = false
		menu_bgm_paused = false

		# Restart the BGM if it was completely stopped.
		if not menu_bgm_player.playing:
			menu_bgm_player.play()


func stop_menu_bgm() -> void:
	menu_bgm_player.stop()
	menu_bgm_player.stream_paused = false

	menu_bgm_started = false
	menu_bgm_paused = false


func enter_gameplay() -> void:
	gameplay_active = true

	# Completely stop the menu BGM.
	menu_bgm_player.stop()
	menu_bgm_paused = true

	# Stop any song preview.
	music_player.stop()


func exit_gameplay() -> void:
	gameplay_active = false
	resume_menu_bgm()


func _on_menu_bgm_finished() -> void:
	if menu_bgm_started and not menu_bgm_paused and not gameplay_active:
		menu_bgm_player.play()


# ==========================================
# SONG PREVIEW FUNCTIONS
# ==========================================

func play_preview(song: AudioStream, duration: float = 20.0) -> void:
	if song == null:
		return

	pause_menu_bgm()

	preview_timer.stop()
	preview_timer.paused = false

	music_player.stop()
	music_player.stream = song
	music_player.stream_paused = false
	music_player.play()

	preview_duration = duration
	preview_paused = false
	preview_timer.start(duration)


func pause_preview() -> void:
	if music_player.playing and not preview_paused:
		preview_paused = true
		music_player.stream_paused = true
		preview_timer.paused = true


func resume_preview() -> void:
	if preview_paused:
		preview_paused = false
		music_player.stream_paused = false
		preview_timer.paused = false


func stop_preview() -> void:
	preview_timer.stop()
	preview_timer.paused = false

	music_player.stop()
	music_player.stream_paused = false

	preview_paused = false


func _on_preview_timer_timeout() -> void:
	stop_preview()


func continue_preview_without_timer() -> void:
	preview_timer.stop()
	preview_timer.paused = false

	if preview_paused:
		music_player.stream_paused = false
		preview_paused = false
