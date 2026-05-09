extends Control

@onready var knight = get_tree().get_first_node_in_group("player")

@onready var heart1 = $CanvasLayer/HeartsMarginContainer/HeartHBoxContainer/Heart1
@onready var heart2 = $CanvasLayer/HeartsMarginContainer/HeartHBoxContainer/Heart2
@onready var heart3 = $CanvasLayer/HeartsMarginContainer/HeartHBoxContainer/Heart3

var hearts = []

func _ready() -> void:

	hearts = [
		heart1,
		heart2,
		heart3
	]

	if knight:
		knight.health_changed.connect(update_hearts)

	update_hearts()


func update_hearts() -> void:

	if knight == null:
		return

	for i in range(hearts.size()):

		hearts[i].visible = i < knight.health
