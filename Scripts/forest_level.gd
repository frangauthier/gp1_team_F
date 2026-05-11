extends Node2D

const REPEAT_WIDTH = 1296
const NUM_COPIES = 5

@onready var dripping_light = $Parallax2D/DrippingLight
@onready var double_light = $Parallax2D/DoubleDripLight2D

var dripping_copies = []
var double_copies = []




func _ready() -> void:


	# ======================
	# Next level connection
	# ======================
	if has_node("Next level"):
		$"Next level".body_entered.connect(_on_next_level_entered)

	# ======================
	# Dead zone connection
	# ======================
	if has_node("DeadZone"):
		$DeadZone.body_entered.connect(_on_dead_zone_entered)
	elif has_node("deadZone"):
		$"deadZone".body_entered.connect(_on_dead_zone_entered)
	elif has_node("DeadZOne"):
		$DeadZOne.body_entered.connect(_on_dead_zone_entered)


func _process(delta: float) -> void:

	# ======================
	# Move lantern copies
	# ======================
	for data in dripping_copies:

		data.node.global_position = dripping_light.global_position + Vector2(data.offset, 0)

	# ======================
	# Move window copies
	# ======================
	for data in double_copies:

		data.node.global_position = double_light.global_position + Vector2(data.offset, 0)

	# ======================
	# Hide UI
	# ======================
	if Input.is_action_just_pressed("hide") and has_node("UI/CanvasLayer"):
		$UI/CanvasLayer.visible = !$UI/CanvasLayer.visible

	# ======================
	# Chicken animation
	# ======================
	if Input.is_action_just_pressed("attack") and has_node("AnimatedSprites/chicken"):

		$AnimatedSprites/chicken.play("move_left")

		var chicken_tween = create_tween()

		chicken_tween.tween_property(
			$AnimatedSprites/chicken,
			"position",
			$AnimatedSprites/chicken.position + Vector2(2000, 0),
			15
		)


func _on_next_level_entered(body: Node2D) -> void:

	if body.is_in_group("player"):

		print("Player reached next level!")

		SceneManager.change_scene("res://Scenes/tutorial.tscn")


func _on_dead_zone_entered(body: Node2D) -> void:

	if body.is_in_group("player"):

		print("Player hit dead zone!")
		
		GameTimer.stop()
		GameTimer.game_over_reason = "You Died"
		SceneManager.change_scene("res://Scenes/game_over_screen.tscn")


func _on_next_level_area_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
