extends Node2D

const REPEAT_WIDTH = 960
const NUM_COPIES = 5

@onready var main_light = $Parallax2D/PointLight2D

var light_copies = []

func _ready() -> void:

	for i in range(-NUM_COPIES, NUM_COPIES + 1):

		if i == 0:
			continue

		var copy = main_light.duplicate()

		$Parallax2D.add_child(copy)

		light_copies.append({
			"node": copy,
			"offset": i * REPEAT_WIDTH
		})

func _process(delta: float) -> void:

	for data in light_copies:

		data.node.global_position = main_light.global_position + Vector2(data.offset, 0)
