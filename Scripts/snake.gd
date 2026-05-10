extends CharacterBody2D

@export var life_time = 10.0
@export var speed = 400.0
@export var gravity: float = 980.0
@export var edge_detection_distance = 30.0
@export var left_bound: float = 0.0  # Left edge of platform
@export var right_bound: float = 0.0  # Right edge of platform
@export var use_bounds: bool = false  # If true, use left/right bounds instead of edge detection

@onready var sprite: AnimatedSprite2D = $SnakeSprite2D

var run_direction = 1 # -1 = left, 1 = right
var elapsed = 0.0
var initial_position: Vector2 = Vector2.ZERO


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if sprite:
		sprite.play("default")
	# Start with random direction
	run_direction = 1 if randf() > 0.5 else -1
	if sprite:
		sprite.flip_h = run_direction > 0
	
	initial_position = global_position
	
	# If bounds not set, auto-calculate from starting position (assuming 4-tile platform ≈ 128px)
	if left_bound == 0.0 and right_bound == 0.0:
		left_bound = initial_position.x - 64
		right_bound = initial_position.x + 64
		use_bounds = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	# apply gravity so the snake stays on the floor
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0

	# Patrol on platform
	velocity.x = run_direction * speed
	if sprite:
		sprite.flip_h = run_direction > 0
	
	elapsed += delta
	move_and_slide()
	
	# Check for platform edge and reverse direction
	check_for_platform_edge()
	
	if life_time > 0 and elapsed > life_time:
		print("cleared snake")
		queue_free()

func check_for_platform_edge() -> void:
	if not is_on_floor():
		return

	# Check bounds first if enabled
	if use_bounds:
		if run_direction > 0 and global_position.x >= right_bound:
			run_direction = -1
		elif run_direction < 0 and global_position.x <= left_bound:
			run_direction = 1
		return

	# Prefer an EdgeRay RayCast2D child for visual tuning
	if has_node("EdgeRay"):
		var ray: RayCast2D = $EdgeRay
		ray.target_position = Vector2(edge_detection_distance * run_direction, 50)
		ray.force_raycast_update()
		if not ray.is_colliding():
			run_direction *= -1
		return

	# Fallback: cast a short physics ray ahead
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(
		global_position,
		global_position + Vector2(edge_detection_distance * run_direction, 50)
	)
	# keep previous behavior: check collision layer 1 by default
	query.collision_mask = 1
	var result = space_state.intersect_ray(query)
	if not result:
		run_direction *= -1

func _on_snake_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage()
		queue_free()
