extends Control

var current_song_data: Dictionary = {}
var current_song_id: String = ""
var popup_tween: Tween
var preview_duration: float = 20.0

# TOP BAR
@onready var back_button: Button = $MainLayout/TopBar/BackButton
@onready var shop_title: Label = $MainLayout/TopBar/ShopTitle
@onready var echo_counter: Control = $MainLayout/TopBar/EchoCounter

# SONG ARTWORK BUTTONS
@onready var phantom_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/PhantomArtwork
@onready var midnight_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/MidnightArtwork
@onready var ascension_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/AscensionArtwork
@onready var phantom_circuit_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/PhantomCircuitArtwork
@onready var velvet_heist_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/VelvetHeistArtwork
@onready var break_the_frame_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/BreakTheFrameArtwork
@onready var last_train_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/LastTrainArtWork
@onready var final_call_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/FinalCurtainCallArtWork
@onready var overdrive_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/OverdriveArtWork
@onready var shattered_halo_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/ShatteredHaloArtWork
@onready var strobe_rain_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/StrobeRainArtWork
@onready var night_handoff_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/NightHandoffArtWork
@onready var neon_afterimage_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/NeonAfterImageArtWork
@onready var final_overdrive_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/FinalOverdriveArtWork
@onready var wrong_side_of_the_glass_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/WrongSideOfTheGlassArtWork
@onready var mask_frequency_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/MaskFrequencyArtWork
@onready var iron_mask_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/IronMaskArtWork
@onready var rooftop_getaway_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/RooftopGetawayArtWork
@onready var quiet_exit_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/QuietExitArtWork
@onready var smoke_and_mirrors_artwork: TextureButton = $MainLayout/ScrollContainer/GalleryMargin/GalleryBackground/SongList/SmokeAndMirrorsArtWork


# SONG DETAILS POPUP
@onready var details_overlay: Control = $DetailsOverlay
@onready var popup_background: Control = $DetailsOverlay/Background
@onready var details_panel: Control = $DetailsOverlay/DetailsPanel
@onready var song_title: Label = $DetailsOverlay/DetailsPanel/PopupLayout/SongTitleMargin/SongTitle
@onready var preview_artwork: TextureRect = $DetailsOverlay/DetailsPanel/PopupLayout/BodyLayoutMargin/BodyLayout/PreviewArtwork


# SONG INFORMATION
@onready var bpm_label: Label = $DetailsOverlay/DetailsPanel/PopupLayout/BodyLayoutMargin/BodyLayout/SongInfo/SongDetails/BPMLabel
@onready var key_label: Label = $DetailsOverlay/DetailsPanel/PopupLayout/BodyLayoutMargin/BodyLayout/SongInfo/SongDetails/KeyLabel
@onready var genre_label: Label = $DetailsOverlay/DetailsPanel/PopupLayout/BodyLayoutMargin/BodyLayout/SongInfo/SongDetails/GenreLabel


# UNLOCK SECTION
@onready var unlock_card: PanelContainer = $DetailsOverlay/DetailsPanel/PopupLayout/UnlockCard
@onready var unlock_title: Label = $DetailsOverlay/DetailsPanel/PopupLayout/UnlockCard/MarginContainer/UnlockInfo/MarginContainer/UnlockTitle
@onready var required_amount: Control = $DetailsOverlay/DetailsPanel/PopupLayout/UnlockCard/MarginContainer/UnlockInfo/EchoInfo/RequiredEcho/RequiredAmount
@onready var owned_amount: Control = $DetailsOverlay/DetailsPanel/PopupLayout/UnlockCard/MarginContainer/UnlockInfo/EchoInfo/OwnedEcho/OwnedAmount

## POPUP ACTIONS
@onready var cancel_button: Button = $DetailsOverlay/DetailsPanel/PopupLayout/PopupActions/CancelButton
@onready var unlock_button: Button = $DetailsOverlay/DetailsPanel/PopupLayout/PopupActions/UnlockButton
@onready var owned_button: Button = $DetailsOverlay/DetailsPanel/PopupLayout/PopupActions/OwnedButton


func _ready() -> void:
	AudioManager.stop_preview()
	AudioManager.resume_menu_bgm()
	
	# Hide popup initially.
	details_overlay.hide()
	details_overlay.modulate.a = 1.0
	details_panel.scale = Vector2.ONE

	# Top bar.
	if is_instance_valid(back_button):
		ButtonTween.add_button(back_button)

	connect_shop_button(
		back_button,
		_on_back_button_pressed,
		"BackButton"
	)

	# Song artwork connections.
	connect_shop_button(
		phantom_artwork,
		_on_song_artwork_pressed.bind(phantom_artwork, "phantom"),
		"PhantomArtwork"
	)

	connect_shop_button(
		midnight_artwork,
		_on_song_artwork_pressed.bind(midnight_artwork, "midnight"),
		"MidnightArtwork"
	)

	connect_shop_button(
		ascension_artwork,
		_on_song_artwork_pressed.bind(ascension_artwork, "ascension"),
		"AscensionArtwork"
	)

	connect_shop_button(
		phantom_circuit_artwork,
		_on_song_artwork_pressed.bind(phantom_circuit_artwork, "phantom_circuit"),
		"PhantomCircuitArtwork"
	)

	connect_shop_button(
		velvet_heist_artwork,
		_on_song_artwork_pressed.bind(velvet_heist_artwork, "velvet_heist"),
		"VelvetHeistArtwork"
	)

	connect_shop_button(
		break_the_frame_artwork,
		_on_song_artwork_pressed.bind(break_the_frame_artwork, "break_the_frame"),
		"BreakTheFrameArtwork"
	)

	connect_shop_button(
		last_train_artwork,
		_on_song_artwork_pressed.bind(last_train_artwork, "last_train"),
		"LastTrainArtWork"
	)

	connect_shop_button(
		final_call_artwork,
		_on_song_artwork_pressed.bind(final_call_artwork, "final_curtain_call"),
		"FinalCurtaiCallArtwork"
	)

	connect_shop_button(
		overdrive_artwork,
		_on_song_artwork_pressed.bind(overdrive_artwork, "overdrive"),
		"OverdriveArtWork"
	)

	connect_shop_button(
		shattered_halo_artwork,
		_on_song_artwork_pressed.bind(shattered_halo_artwork, "shattered_halo"),
		"ShatteredHaloArtWork"
	)

	connect_shop_button(
		strobe_rain_artwork,
		_on_song_artwork_pressed.bind(strobe_rain_artwork, "strobe_rain"),
		"StrobeRainArtWork"
	)

	connect_shop_button(
		night_handoff_artwork,
		_on_song_artwork_pressed.bind(night_handoff_artwork, "night_handoff"),
		"NightHandoffArtWork"
	)

	connect_shop_button(
		neon_afterimage_artwork,
		_on_song_artwork_pressed.bind(neon_afterimage_artwork, "neon_after_image"),
		"NeonAfterImageArtWork"
	)

	connect_shop_button(
		final_overdrive_artwork,
		_on_song_artwork_pressed.bind(final_overdrive_artwork, "final_over_drive"),
		"NightHandoffArtWork"
	)

	connect_shop_button(
		wrong_side_of_the_glass_artwork,
		_on_song_artwork_pressed.bind(wrong_side_of_the_glass_artwork, "wrong_side_of_the_glass"),
		"WrongSideOfTheGlassArtWork"
	)

	connect_shop_button(
		mask_frequency_artwork,
		_on_song_artwork_pressed.bind(mask_frequency_artwork, "mask_frequency"),
		"MaskFrequencyArtWork"
	)

	connect_shop_button(
		iron_mask_artwork,
		_on_song_artwork_pressed.bind(iron_mask_artwork, "iron_mask"),
		"IronMaskArtWork"
	)

	connect_shop_button(
		rooftop_getaway_artwork,
		_on_song_artwork_pressed.bind(rooftop_getaway_artwork, "rooftop_getaway"),
		"RooftopGetawayArtWork"
	)

	connect_shop_button(
		quiet_exit_artwork,
		_on_song_artwork_pressed.bind(quiet_exit_artwork, "quiet_exit"),
		"QuietExitArtWork"
	)

	connect_shop_button(
		smoke_and_mirrors_artwork,
		_on_song_artwork_pressed.bind(smoke_and_mirrors_artwork, "smoke_and_mirrors"),
		"SmokeAndMirrorsArtWork"
	)


	# Popup buttons.
	ButtonTween.add_button(cancel_button)
	ButtonTween.add_button(unlock_button)

	# OWNED is a status, not an action: hidden by default and never pressable.
	owned_button.disabled = true
	owned_button.hide()

	connect_shop_button(
		cancel_button,
		_on_cancel_button_pressed,
		"CancelButton"
	)

	connect_shop_button(
		unlock_button,
		_on_unlock_button_pressed,
		"UnlockButton"
	)

	# Popup mouse handling.
	popup_background.mouse_filter = Control.MOUSE_FILTER_STOP
	details_panel.mouse_filter = Control.MOUSE_FILTER_STOP

	popup_background.gui_input.connect(
		_on_popup_background_input
	)

	refresh_echo_counter()


# ===================================
# BUTTON CONNECTION
# ===================================

func connect_shop_button(
	button: BaseButton,
	callback: Callable,
	node_name: String
) -> void:

	if not is_instance_valid(button):
		push_error(node_name + " was not found. Check its node path!")
		return

	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)

	if button is Button:
		ButtonTween.add_button(button)
	else:
		ButtonTween.add_control(button)


# ===================================
# SONG ARTWORK CLICK
# ===================================

func _on_song_artwork_pressed(
	card: TextureButton,
	song_id: String
) -> void:

	animate_song_card(card)

	# Use the card's texture as a fallback cover.
	open_song_details(song_id, card.texture_normal)


# ===================================
# SONG CARD ANIMATION
# ===================================

func animate_song_card(card: Control) -> Tween:

	var original_scale := card.scale

	card.pivot_offset = card.size / 2

	var tween := create_tween()

	# Shrink.
	tween.tween_property(
		card,
		"scale",
		original_scale * 0.95,
		0.07
	)

	# Bounce back.
	tween.tween_property(
		card,
		"scale",
		original_scale,
		0.16
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	return tween


# ===================================
# SONG DETAILS POPUP
# ===================================

func open_song_details(
	song_id: String,
	fallback_cover: Texture2D = null
) -> void:

	if not GameData.SONGS.has(song_id):
		push_error("Unknown song ID: " + song_id)
		return

	current_song_id = song_id
	current_song_data = GameData.SONGS[song_id].duplicate(true)

	var song: Dictionary = current_song_data
	
	# Play selected song preview.
	var audio_path: String = str(song.get("audio", ""))
	var preview_audio: AudioStream = load(audio_path) as AudioStream

	if preview_audio != null:
		AudioManager.play_preview(preview_audio, preview_duration)
	else:
		push_error("Could not load song preview: " + audio_path)
	# Song title.
	song_title.text = str(
		song.get("title", "Unknown Song")
	)

	# Song artwork.
	var artwork: Variant = song.get("cover", null)

	if not (artwork is Texture2D):
		artwork = fallback_cover

	if artwork is Texture2D:
		preview_artwork.texture = artwork
	else:
		preview_artwork.texture = null

	# Song information.
	bpm_label.text = "BPM: " + str(song.get("bpm", "—"))
	key_label.text = "KEY: " + str(song.get("key", "—"))
	genre_label.text = "GENRE: " + str(song.get("genre", "—"))

	# Unlock information.
	var price := int(song.get("price", -1))
	var is_unlocked := bool(song.get("unlocked", false))

	unlock_title.text = "UNLOCK REQUIREMENTS"

	if price >= 0:
		required_amount.call("set_amount", price)
	else:
		required_amount.call("set_message", "PRICE NOT SET")

	unlock_card.visible = not is_unlocked

	# The words are in the button images now, so only show/hide/disable.
	if is_unlocked:
		unlock_button.hide()
		owned_button.show()

	elif price < 0:
		owned_button.hide()
		unlock_button.show()
		unlock_button.disabled = true

	else:
		owned_button.hide()
		unlock_button.show()
		unlock_button.disabled = GameData.echo < price

	refresh_echo_counter()
	refresh_owned_echo()

	animate_popup_open()


# ===================================
# POPUP OPENING ANIMATION
# ===================================

func animate_popup_open() -> void:

	if popup_tween and popup_tween.is_running():
		popup_tween.kill()

	details_overlay.show()
	details_overlay.z_index = 100
	details_overlay.modulate.a = 0.0

	popup_background.z_index = 0
	details_panel.z_index = 1

	details_panel.show()
	details_panel.pivot_offset = details_panel.size / 2
	details_panel.scale = Vector2(0.90, 0.90)

	popup_tween = create_tween()
	popup_tween.set_parallel(true)

	# Fade in overlay.
	popup_tween.tween_property(
		details_overlay,
		"modulate:a",
		1.0,
		0.18
	)

	# Zoom in panel.
	popup_tween.tween_property(
		details_panel,
		"scale",
		Vector2.ONE,
		0.25
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ===================================
# POPUP CLOSING ANIMATION
# ===================================

func close_song_details() -> void:

	if not details_overlay.visible:
		return
	
	AudioManager.stop_preview()
	
	if popup_tween and popup_tween.is_running():
		popup_tween.kill()

	popup_tween = create_tween()
	popup_tween.set_parallel(true)

	# Fade out overlay.
	popup_tween.tween_property(
		details_overlay,
		"modulate:a",
		0.0,
		0.15
	)

	# Zoom out panel.
	popup_tween.tween_property(
		details_panel,
		"scale",
		Vector2(0.90, 0.90),
		0.15
	)

	popup_tween.set_parallel(false)
	popup_tween.tween_callback(_finish_popup_close)


func _finish_popup_close() -> void:

	details_overlay.hide()
	details_overlay.modulate.a = 1.0
	details_panel.scale = Vector2.ONE

	current_song_data.clear()
	current_song_id = ""
	
	AudioManager.resume_menu_bgm()


# ===================================
# CANCEL BUTTON
# ===================================

func _on_cancel_button_pressed() -> void:
	SoundManager.play("menu_select", -15.0)
	close_song_details()


# ===================================
# POPUP BACKGROUND INPUT
# ===================================

func _on_popup_background_input(event: InputEvent) -> void:

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			close_song_details()

	elif event is InputEventScreenTouch:
		if event.pressed:
			close_song_details()


# ===================================
# ECHO DISPLAY
# ===================================

func refresh_echo_counter() -> void:

	if is_instance_valid(echo_counter):
		echo_counter.call("update_echo_display")


func refresh_owned_echo() -> void:
	if is_instance_valid(owned_amount):
		owned_amount.call("set_amount", GameData.echo)


# ===================================
# UNLOCK BUTTON
# ===================================

func _on_unlock_button_pressed() -> void:
	if current_song_id.is_empty():
		return

	if not GameData.SONGS.has(current_song_id):
		return

	var song: Dictionary = GameData.SONGS[current_song_id]

	# Prevent purchasing an already unlocked song.
	if bool(song.get("unlocked", false)):
		return

	var price: int = int(song.get("price", -1))

	if price < 0:
		push_warning("No price configured for: " + current_song_id)
		return

	# Check ECHO balance.
	if GameData.echo < price:
		print("Not enough ECHO!")
		return

	# Deduct ECHO.
	GameData.echo -= price

	# Unlock song.
	GameData.SONGS[current_song_id]["unlocked"] = true
	print("========== PURCHASE DEBUG ==========")
	print("Purchased song: ", current_song_id)
	print("Unlocked status: ", GameData.SONGS[current_song_id]["unlocked"])
	print("Remaining ECHO: ", GameData.echo)
	print("====================================")

	# Update local song data.
	current_song_data = GameData.SONGS[current_song_id].duplicate(true)

	# Update ECHO displays.
	refresh_echo_counter()
	refresh_owned_echo()

	# Update unlock interface: swap UNLOCK for OWNED.
	SoundManager.play("menu_select", -15.0)
	unlock_card.hide()
	unlock_button.hide()
	owned_button.show()

	# Save changes.
	SaveManager.save_game()

	print("SONG UNLOCKED: ", current_song_id)
	print("REMAINING ECHO: ", GameData.echo)


# ===================================
# TOP BAR
# ===================================

func _on_back_button_pressed() -> void:
	SoundManager.play("back", -10.0)
	AudioManager.stop_preview()
	TransitionManager.change_scene_with_transition(
		"res://scenes/HubMenu.tscn"
	)
