extends CharacterBody2D

@export var life_time = 10.0
@export var speed = 300.0
@export var detection_range = 300.0
@export var gravity: float = 980.0

@onready var sprite: AnimatedSprite2D = $SnakeSprite2D

var player: Node2D = null
var is_running = false
var run_direction = 0 # -1 = left, 1 = right
var elapsed = 0.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("snake")
	_find_player()
	if sprite:
		sprite.play("default")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	# apply gravity so the snake stays on the floor
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0

	if not player:
		_find_player()

	check_for_player()
	if is_running and player:
		run_direction = 1 if player.global_position.x > global_position.x else -1
		velocity.x = run_direction * speed
		if sprite:
			sprite.flip_h = run_direction > 0
	else:
		velocity.x = 0.0
	
	elapsed += delta
	move_and_slide()
	
	if life_time > 0 and elapsed > life_time:
		print("cleared snake")
		queue_free()
		
func check_for_player() -> void:
	if not player:
		return
	var distance = global_position.distance_to(player.global_position)
	if distance <= detection_range:
		is_running = true
		if sprite:
			sprite.play("default")
	else:
		is_running = false

func _find_player() -> void:
	var players = get_tree().get_nodes_in_group("player")
	player = players[0] if players.size() > 0 else null

func _on_snake_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		queue_free()
