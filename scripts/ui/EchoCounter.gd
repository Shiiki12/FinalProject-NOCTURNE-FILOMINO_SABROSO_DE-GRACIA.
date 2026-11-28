extends Control

@onready var amount_label: Label = $Panel/AmountLabel


func _ready() -> void:
	update_echo_display()


func update_echo_display() -> void:
	amount_label.text = format_echo_amount(GameData.echo)


func format_echo_amount(value: int) -> String:
	var digits := str(value)
	var formatted := ""
	var count := 0

	for i in range(digits.length() - 1, -1, -1):
		formatted = digits[i] + formatted
		count += 1

		if count % 3 == 0 and i > 0:
			formatted = "," + formatted

	return formatted
