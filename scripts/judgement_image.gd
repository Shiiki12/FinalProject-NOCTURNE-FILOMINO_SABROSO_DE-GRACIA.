
extends TextureRect

@onready var judgement_label: Label = $JudgementLabel

var anim_tween: Tween

const PERFECT_TEXTURE: Texture2D = preload("res://assets/UI/gameplay ui/Perfect.png")
const GREAT_TEXTURE: Texture2D = preload("res://assets/UI/gameplay ui/Great.png")
const GOOD_TEXTURE: Texture2D = preload("res://assets/UI/gameplay ui/Good.png")
const MISS_TEXTURE: Texture2D = preload("res://assets/UI/gameplay ui/Miss.png")

const JUDGEMENT_TEXTURES: Dictionary = {
	"PERFECT": PERFECT_TEXTURE,
	"GREAT": GREAT_TEXTURE,
	"GOOD": GOOD_TEXTURE,
	"MISS": MISS_TEXTURE
}

const LABEL_OFFSET_Y: float = 25.0


func _ready() -> void:
	visible = false

	# Make the label fill the judgement image.
	judgement_label.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# Center the text.
	judgement_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judgement_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	# Move the text slightly downward.
	judgement_label.position.y += LABEL_OFFSET_Y


func show_judgement(judgement: String) -> void:
	if not JUDGEMENT_TEXTURES.has(judgement):
		push_warning("Unknown judgement: " + judgement)
		return

	# Select the individual PNG.
	texture = JUDGEMENT_TEXTURES[judgement]

	# Update the judgement text.
	judgement_label.text = judgement + "!"

	# Set font size for each judgement.
	if judgement == "PERFECT":
		judgement_label.add_theme_font_size_override(
			"font_size",
			25
		)
	else:
		judgement_label.add_theme_font_size_override(
			"font_size",
			30
		)

	# Stop the previous animation.
	if anim_tween and anim_tween.is_running():
		anim_tween.kill()

	# Reset animation properties.
	visible = true
	scale = Vector2(0.65, 0.65)
	modulate.a = 1.0

	# Pop animation.
	anim_tween = create_tween()

	anim_tween.tween_property(
		self,
		"scale",
		Vector2.ONE,
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Keep the judgement visible briefly.
	anim_tween.tween_interval(0.35)

	# Fade out.
	anim_tween.tween_property(
		self,
		"modulate:a",
		0.0,
		0.2
	)

	anim_tween.tween_callback(func() -> void:
		visible = false
	)
