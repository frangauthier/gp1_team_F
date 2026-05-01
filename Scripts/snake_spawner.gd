extends Node2D

@export var snake_scene: PackedScene = preload("res://Scenes/snake.tscn")
@export var spawn_interval = 6.0
@export var spawn_margin = 150.0
@export var max_alive = 3
@export var spawn_on_ready = true

@onready var spawn_timer: Timer = $SpawnSnakeTimer

var player: Node2D = null

func _ready() -> void:
	randomize()
	player = _find_player()
	if spawn_timer:
		spawn_timer.wait_time = spawn_interval
		if spawn_on_ready:
			spawn_timer.start()

func _on_spawn_snake_timer_timeout() -> void:
	spawn_snake()

func spawn_snake() -> void:
	if not snake_scene:
		return
	if max_alive > 0 and get_tree().get_nodes_in_group("snake").size() >= max_alive:
		return

	if not player:
		player = _find_player()
	if not player:
		return

	var spawn_position = _pick_spawn_position(player)
	var snake = snake_scene.instantiate()
	add_child(snake)
	snake.global_position = spawn_position

func _pick_spawn_position(player_node: Node2D) -> Vector2:
	var camera := player_node.get_node_or_null("Camera2D") as Camera2D
	if camera:
		var viewport_size: Vector2 = get_viewport().get_visible_rect().size
		var world_size: Vector2 = viewport_size * camera.zoom
		var half = world_size * 0.5
		var visible_rect = Rect2(camera.global_position - half, world_size)

		var side = randi() % 2
		var position = Vector2.ZERO
		if side == 0:
			position.x = visible_rect.position.x - spawn_margin
		else:
			position.x = visible_rect.position.x + visible_rect.size.x + spawn_margin
		position.y = randf_range(visible_rect.position.y, visible_rect.position.y + visible_rect.size.y)
		return position

	var offset_x = spawn_margin if randi() % 2 == 0 else -spawn_margin
	var offset_y = randf_range(-spawn_margin * 0.4, spawn_margin * 0.4)
	return player_node.global_position + Vector2(offset_x, offset_y)

func _find_player() -> Node2D:
	var players = get_tree().get_nodes_in_group("player")
	return players[0] if players.size() > 0 else null
