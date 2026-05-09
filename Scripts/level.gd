extends Node2D

const REPEAT_WIDTH = 1296
const NUM_COPIES = 5

@onready var dripping_light = $Parallax2D/DrippingLight
@onready var double_light = $Parallax2D/DoubleDripLight2D

var dripping_copies = []
var double_copies = []

var skull_scene = preload("res://Scenes/skull.tscn")


func _ready() -> void:

	# =========================
	# Repeating lantern lights
	# =========================
	for i in range(-NUM_COPIES, NUM_COPIES + 1):

		if i == 0:
			continue

		var copy = dripping_light.duplicate()

		$Parallax2D.add_child(copy)

		dripping_copies.append({
			"node": copy,
			"offset": i * REPEAT_WIDTH
		})

	# ========================
	# Repeating window lights
	# ========================
	for i in range(-NUM_COPIES, NUM_COPIES + 1):

		if i == 0:
			continue

		var copy = double_light.duplicate()

		$Parallax2D.add_child(copy)

		double_copies.append({
			"node": copy,
			"offset": i * REPEAT_WIDTH
		})

	# ======================
	# Skull spawn timer
	# ======================
	if has_node("SpawnSkullTimer"):
		$SpawnSkullTimer.wait_time = 2.0
		$SpawnSkullTimer.start()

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


func spawn_skull(spawn_margin: float = 150.0) -> void:

	if not has_node("Knight/Camera2D"):
		return

	var camera: Camera2D = $Knight/Camera2D

	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var world_size: Vector2 = viewport_size * camera.zoom
	var half = world_size * 0.5

	var visible_rect = Rect2(camera.global_position - half, world_size)

	var side = randi() % 3

	var position = Vector2.ZERO

	match side:

		0: # left
			position.x = visible_rect.position.x - spawn_margin
			position.y = randf_range(
				visible_rect.position.y,
				visible_rect.position.y + visible_rect.size.y
			)

		1: # right
			position.x = visible_rect.position.x + visible_rect.size.x + spawn_margin
			position.y = randf_range(
				visible_rect.position.y,
				visible_rect.position.y + visible_rect.size.y
			)

		2: # top
			position.y = visible_rect.position.y - spawn_margin
			position.x = randf_range(
				visible_rect.position.x,
				visible_rect.position.x + visible_rect.size.x
			)

	var skull = skull_scene.instantiate()

	add_child(skull)

	skull.global_position = position

	if has_node("Knight"):
		skull.launch($Knight)


func spawn_hound() -> void:
	pass


func _on_spawn_skull_timer_timeout() -> void:

	if has_node("SpawnSkullTimer"):
		spawn_skull()


func _on_next_level_entered(body: Node2D) -> void:

	if body.is_in_group("player"):

		print("Player reached next level!")

		SceneManager.change_scene("res://Scenes/level_final.tscn")


func _on_dead_zone_entered(body: Node2D) -> void:

	if body.is_in_group("player"):

		print("Player hit dead zone!")

		SceneManager.change_scene("res://Scenes/game_over_screen.tscn")
