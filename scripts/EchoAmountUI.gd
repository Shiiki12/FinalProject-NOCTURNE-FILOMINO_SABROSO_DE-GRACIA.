extends Control

@onready var amount_label: Label = $AmountLabel

func set_amount(amount: int) -> void:
	amount_label.text = format_amount(amount)

func set_message(message: String) -> void:
	amount_label.text = message

func format_amount(value: int) -> String:
	var digits := str(value)
	var formatted := ""
	var count := 0

	for i in range(digits.length() - 1, -1, -1):
		formatted = digits[i] + formatted
		count += 1

		if count % 3 == 0 and i > 0:
			formatted = "," + formatted

	return formatted
