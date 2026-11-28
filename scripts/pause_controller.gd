
extends Node

@onready var gameplay = get_parent()
@onready var pause_panel = get_parent().get_node("PauseLayer/PausePanel")
@onready var menu_button: Button = get_parent().get_node("PauseLayer/MenuButton")
@onready var resume_countdown: Label = get_parent().get_node("PauseLayer/ResumeCountdown")

var is_counting_down: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS

	pause_panel.hide()

	# Global button animations
	ButtonTween.add_button(menu_button)

	ButtonTween.add_button(
		get_parent().get_node("PauseLayer/PausePanel/PauseButtons/ContinueButton")
	)
	ButtonTween.add_button(
		get_parent().get_node("PauseLayer/PausePanel/PauseButtons/RestartButton")
	)
	ButtonTween.add_button(
		get_parent().get_node("PauseLayer/PausePanel/PauseButtons/QuitButton")
	)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not event.is_echo():
		# Animate the burger when Esc is pressed
		ButtonTween.animate_press_effect(menu_button)

		if pause_panel.visible:
			close_pause_menu()
		else:
			open_pause_menu()

		get_viewport().set_input_as_handled()


func open_pause_menu() -> void:
	# Pause gameplay music.
	gameplay.get_node("MusicPlayer").stream_paused = true

	# Make sure menu BGM does not play over gameplay.
	AudioManager.pause_menu_bgm()

	pause_panel.show()
	get_tree().paused = true


func close_pause_menu() -> void:
	pause_panel.hide()
	start_resume_countdown()


func start_resume_countdown() -> void:
	if is_counting_down:
		return

	is_counting_down = true
	resume_countdown.show()

	for number in range(5, 0, -1):
		resume_countdown.text = str(number)
		
		SoundManager.play("back", -5.0)
		await get_tree().create_timer(1.0, true, false, true).timeout

	resume_countdown.text = "GO!"
	
	SoundManager.play("disabled", -5.0)
	await get_tree().create_timer(0.5, true, false, true).timeout

	resume_countdown.hide()

	# Resume gameplay music only.
	gameplay.get_node("MusicPlayer").stream_paused = false

	get_tree().paused = false
	is_counting_down = false


func restart_song() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func quit_to_menu() -> void:
	get_tree().paused = false

	AudioManager.exit_gameplay()

	TransitionManager.change_scene_with_transition(
		"res://scenes/HubMenu.tscn"
	)


func _on_menu_button_pressed() -> void:
	if pause_panel.visible:
		close_pause_menu()
	else:
		open_pause_menu()


func _on_continue_button_pressed() -> void:
	close_pause_menu()


func _on_restart_button_pressed() -> void:
	restart_song()


func _on_quit_button_pressed() -> void:
	quit_to_menu()
