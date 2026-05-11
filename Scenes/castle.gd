extends Node2D

const REPEAT_WIDTH = 960
const NUM_COPIES = 5

@onready var lantern_light = $Parallax2D/PointLight2D
@onready var window_light = $Parallax2D/PointLight2D2

var lantern_copies = []
var window_copies = []

func _ready() -> void:
	
	# Lantern light copies
	for i in range(-NUM_COPIES, NUM_COPIES + 1):

		if i == 0:
			continue

		var copy = lantern_light.duplicate()

		$Parallax2D.add_child(copy)

		lantern_copies.append({
			"node": copy,
			"offset": i * REPEAT_WIDTH
		})

	# Window light copies
	for i in range(-NUM_COPIES, NUM_COPIES + 1):

		if i == 0:
			continue

		var copy = window_light.duplicate()

		$Parallax2D.add_child(copy)

		window_copies.append({
			"node": copy,
			"offset": i * REPEAT_WIDTH
		})

func _process(delta: float) -> void:

	# Move lantern copies
	for data in lantern_copies:

		data.node.global_position = lantern_light.global_position + Vector2(data.offset, 0)

	# Move window copies
	for data in window_copies:

		data.node.global_position = window_light.global_position + Vector2(data.offset, 0)




func _on_dead_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameTimer.stop()
		GameTimer.game_over_reason = "You Died"
		SceneManager.change_scene("res://Scenes/game_over_screen.tscn")

func _on_next_level_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		print("Player reached next level!")
		SceneManager.change_scene("res://Scenes/level_final.tscn")
