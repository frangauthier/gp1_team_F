extends Node2D

var skull_scene = preload("res://Scenes/skull.tscn")
var skull = skull_scene.instantiate()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$SpawnSkullTimer.wait_time = 2.0
	$SpawnSkullTimer.start()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("hide"):
		$UI/CanvasLayer.visible = !$UI/CanvasLayer.visible 
	if Input.is_action_just_pressed("ui_right") or Input.is_action_just_pressed("ui_left"):
		pass
	
	# animate chicken
	if Input.is_action_just_pressed("attack"):
		$AnimatedSprites/chicken.play("move_left")
		var chicken_tween = create_tween()
		chicken_tween.tween_property($AnimatedSprites/chicken, "position", $AnimatedSprites/chicken.position + Vector2(2000,0),15)


func spawn_skull(spawn_margin: float = 150.0) -> void:
	var camera: Camera2D = $Knight/Camera2D
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var world_size: Vector2 = viewport_size * camera.zoom
	var half = world_size * 0.5
	var visible_rect = Rect2(camera.global_position - half, world_size)

	var side = randi() % 4
	var position = Vector2.ZERO
	match side:
		0:
			position.x = visible_rect.position.x - spawn_margin
			position.y = randf_range(visible_rect.position.y, visible_rect.position.y + visible_rect.size.y)
		1:
			position.x = visible_rect.position.x + visible_rect.size.x + spawn_margin
			position.y = randf_range(visible_rect.position.y, visible_rect.position.y + visible_rect.size.y)
		2:
			position.y = visible_rect.position.y - spawn_margin
			position.x = randf_range(visible_rect.position.x, visible_rect.position.x + visible_rect.size.x)
		3:
			position.y = visible_rect.position.y + visible_rect.size.y + spawn_margin
			position.x = randf_range(visible_rect.position.x, visible_rect.position.x + visible_rect.size.x)
	
	var skull_scene = preload("res://Scenes/skull.tscn")
	var skull = skull_scene.instantiate()
	add_child(skull)
	skull.global_position = position
	skull.launch($Knight.global_position)


func _on_spawn_skull_timer_timeout() -> void:
	spawn_skull()
