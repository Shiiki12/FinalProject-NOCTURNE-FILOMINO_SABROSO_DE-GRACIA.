extends Node

var fps_display_enabled: bool = true
var hit_sound_enabled: bool = true
var background_dim_enabled: bool = true
var hit_effects_enabled: bool = true
var previous_scene_path: String = ""

var echo: int = 0
var player_name: String = "PLAYER NAME"
var result_reward_claimed: bool = false

var selected_song_id: String = "phantom"
var selected_difficulty: String = "NORMAL"

var tutorial_mode: bool = false

var result_score: int = 0
var result_accuracy: float = 0.0
var result_max_combo: int = 0

var result_perfect_count: int = 0
var result_great_count: int = 0
var result_good_count: int = 0
var result_miss_count: int = 0

var result_song_id: String = ""
var result_difficulty: String = ""

var SONGS: Dictionary = {
	"phantom": {
		"title": "PHANTOM THIEF'S CALL",
		"audio": "res://audio/songs/Phantom Thief Call.mp3",
		"bpm": 134.0,
		"key": "E MINOR",
		"genre": "ACID JAZZ ROCK",
		"cover": preload("res://assets/Song Cover/PhantomThiefCall.png"),
		"price": 0,
		"unlocked": true
	},

	"midnight": {
		"title": "MIDNIGHT REBELLION",
		"audio": "res://audio/songs/Midnight Rebellion.mp3",
		"bpm": 74.0,
		"key": "F MINOR",
		"genre": "ROCK/ELECTRONIC",
		"cover": preload("res://assets/Song Cover/MidnightRebellion.png"),
		"price": 0,
		"unlocked": true
	},

	"ascension": {
		"title": "NOCTURNE ASCENSION",
		"audio": "res://audio/songs/Nocturne Ascension.mp3",
		"bpm": 84.0,
		"key": "D# MINOR",
		"genre": "CINEMATIC",
		"cover": preload("res://assets/Song Cover/NocturneAscension.png"),
		"price": 0,
		"unlocked": true
	},

	"phantom_circuit":{
		"title": "PHANTOM CIRCUIT",
		"audio": "res://audio/songs/Phantom Circuit.mp3",
		"bpm": 136.0,
		"key": "A MINOR",
		"genre": "ELECTRO FUNK",
		"cover": preload("res://assets/Song Cover/PhantomCircuit.png"),
		"price": 500.0,
		"unlocked": false
	},

	"velvet_heist": {
		"title": "VELVET HEIST",
		"audio": "res://audio/songs/Velvet Heist.mp3",
		"bpm": 124.0,
		"key": "F# MAJOR",
		"genre": "ELECTRO SWING",
		"cover": preload("res://assets/Song Cover/VelvetHeist.png"),
		"price": 500.0,
		"unlocked": false
	},

	"break_the_frame": {
		"title": "BREAK THE FRAME",
		"audio": "res://audio/songs/BreaktheFrame.mp3",
		"bpm": 146.0,
		"key": "D MINOR",
		"genre": "ALTERNATIVE ROCK",
		"cover": preload("res://assets/Song Cover/BreaktheFrame.png"),
		"price": 500.0,
		"unlocked": false
	},

	"last_train": {
		"title": "LAST TRAIN BEFORE DAWN",
		"audio": "res://audio/songs/Last Train before dawn.mp3",
		"bpm": 96.0,
		"key": "C MAJOR",
		"genre": "DARK R&B",
		"cover": preload("res://assets/Song Cover/lasttrain.png"),
		"price": 800.0,
		"unlocked": false
	},

	"final_curtain_call": {
		"title": "FINAL CURTAIN CALL",
		"audio": "res://audio/songs/FinalCurtainCall.mp3",
		"bpm": 161.0,
		"key": "D MINOR",
		"genre": "ORCHESTRAL ROCK",
		"cover": preload("res://assets/Song Cover/FinalCurtainCall.png"),
		"price": 800.0,
		"unlocked": false
	},

	"overdrive":{
		"title": "OVERDRIVE",
		"audio": "res://audio/songs/Overdrive.mp3",
		"bpm": 107.0,
		"key": "E♭ MINOR",
		"genre": "NEUROFUNK",
		"cover": preload("res://assets/Song Cover/OverDrive.png"),
		"price": 800.0,
		"unlocked": false
	},

	"shattered_halo": {
		"title": "SHATTERED HALO",
		"audio": "res://audio/songs/ShatteredHalo.mp3",
		"bpm": 126.0,
		"key": "D MINOR",
		"genre": "DARK SYNTH ROCK",
		"cover": preload("res://assets/Song Cover/ShatteredHalo.png"),
		"price": 1100.0,
		"unlocked": false
	},
	
	"strobe_rain": {
		"title": "STROBE RAIN",
		"audio": "res://audio/songs/Strobe_Rain.mp3",
		"bpm": 110.0,
		"key": "B MINOR",
		"genre": "SYNTHWAVE",
		"cover": preload("res://assets/Song Cover/Strobe_Rain.png"),
		"price": 1100.0,
		"unlocked": false
	},
	
	"night_handoff": {
		"title": "NIGHT HANDOFF",
		"audio": "res://audio/songs/Night_Handoff.mp3",
		"bpm": 120.0,
		"key": "D MINOR",
		"genre": "ALTERNATIVE POP",
		"cover": preload("res://assets/Song Cover/Night_Handoff.png"),
		"price": 1100.0,
		"unlocked": false
	},
	
	"neon_after_image": {
		"title": "NEON AFTERIMAGE",
		"audio": "res://audio/songs/Neon_AfterImage.mp3",
		"bpm": 144.0,
		"key": "C♯ MINOR",
		"genre": "FUTURE FUNK",
		"cover": preload("res://assets/Song Cover/Neon_AfterImage.png"),
		"price": 1400.0,
		"unlocked": false
	},
	
	"final_over_drive": {
		"title": "FINAL OVERDRIVE",
		"audio": "res://audio/songs/Final_Overdrive.mp3",
		"bpm": 117.0,
		"key": "F MINOR",
		"genre": "ELECTRONIC",
		"cover": preload("res://assets/Song Cover/Final_Overdrive.png"),
		"price": 1400.0,
		"unlocked": false
	},
	
	"wrong_side_of_the_glass": {
		"title": "WRONG SIDE OF THE GLASS",
		"audio": "res://audio/songs/WrongSideofTheGlass.mp3",
		"bpm": 100.0,
		"key": "B♭ MINOR",
		"genre": "J-ROCK",
		"cover": preload("res://assets/Song Cover/WrongSideoftheGlass.png"),
		"price": 1400.0,
		"unlocked": false
	},
	
	"mask_frequency": {
		"title": "MASK FREQUENCY",
		"audio": "res://audio/songs/Mask Frequency.mp3",
		"bpm": 128.0,
		"key": "E MINOR",
		"genre": "ELECTRO HOUSE",
		"cover": preload("res://assets/Song Cover/MaskFrequency.png"),
		"price": 1700.0,
		"unlocked": false
	},
	
	"iron_mask": {
		"title": "IRON MASK",
		"audio": "res://audio/songs/Iron Mask.mp3",
		"bpm": 150.0,
		"key": "D MINOR",
		"genre": "HARD ROCK",
		"cover": preload("res://assets/Song Cover/Iron Mask.png"),
		"price": 1700.0,
		"unlocked": false
	},
	
	"rooftop_getaway": {
		"title": "ROOFTOP GETAWAY",
		"audio": "res://audio/songs/Rooftop Getaway.mp3",
		"bpm": 125.0,
		"key": "D MINOR",
		"genre": "CITY-POP",
		"cover": preload("res://assets/Song Cover/Rooftop Getaway.png"),
		"price": 1700.0,
		"unlocked": false
	},
	
	"quiet_exit": {
		"title": "QUIET EXIT",
		"audio": "res://audio/songs/Quiet Exit.mp3",
		"bpm": 81.0,
		"key": "C MINOR",
		"genre": "PIANO ROCK",
		"cover": preload("res://assets/Song Cover/Quiet Exit.png"),
		"price": 2000.0,
		"unlocked": false
	},
	
	"smoke_and_mirrors": {
		"title": "SMOKE AND MIRRORS",
		"audio": "res://audio/songs/Smoke and Mirrors.mp3",
		"bpm": 95.0,
		"key": "A MINOR",
		"genre": "BOOM-BAP FUNK",
		"cover": preload("res://assets/Song Cover/Smoke and Mirrors.png"),
		"price": 2000.0,
		"unlocked": false
	},
}


const DIFFICULTY_SPEEDS = {
	"EASY": 320.0,
	"NORMAL": 450.0,
	"HARD": 620.0
}
