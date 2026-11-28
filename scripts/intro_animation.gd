extends AnimatedSprite2D

func _ready() -> void:
	play("default")
	SoundManager.play("introsfx", -5.0)


func _on_animation_finished() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
