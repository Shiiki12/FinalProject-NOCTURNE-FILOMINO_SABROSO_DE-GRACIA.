extends Control

@onready var price_label: Label = $PriceLabel


func set_required_echo(price: int) -> void:
	price_label.text = str(price) + " ECHO REQUIRED"
