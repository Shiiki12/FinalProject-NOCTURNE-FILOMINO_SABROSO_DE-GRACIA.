extends Node

const POOL_SIZE: int = 8

var sounds: Dictionary = {
	"lane_click": preload("res://audio/sfx/laneclick.wav"),
	"tap": preload("res://audio/sfx/tap.wav"),
	"hold_tick": preload("res://audio/sfx/hold_tick.wav"),
	"menu_move": preload("res://audio/sfx/menu_move.mp3"),
	"menu_select": preload("res://audio/sfx/select.mp3"),
	"play": preload("res://audio/sfx/play.wav"),
	"back": preload("res://audio/sfx/back.wav"),
	"disabled": preload("res://audio/sfx/disabled.wav"),
	"transitionsound": preload("res://audio/sfx/transitionsound.mp3"),
	"introsfx": preload("res://audio/sfx/intro.mp3"),
}

var players: Array[AudioStreamPlayer] = []

func _ready() -> void:
	# A small pool of players lets sounds overlap, which fast notes need.
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		add_child(player)
		players.append(player)

func play(sound_name: String, volume_db: float = 0.0) -> void:
	var stream = sounds.get(sound_name)
	if stream == null:
		push_warning("Unknown sound: " + sound_name)
		return

	# Use the first player that isn't busy.
	for player in players:
		if not player.playing:
			player.stream = stream
			player.volume_db = volume_db
			player.play()
			return

	# All players are busy, so reuse the first one.
	players[0].stream = stream
	players[0].volume_db = volume_db
	players[0].play()
