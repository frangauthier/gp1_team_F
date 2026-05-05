extends CharacterBody2D

@export var life_time = 10.0
@export var speed = 400.0
@export var detection_range = 300.0
@export var gravity: float = 980.0

var player = null
var is_running = false
var run_direction = 0 # -1 = left, 1 = right
var elapsed = 0.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# find player
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
	$HoundAnimatedSprite2D.play("idle")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	# apply gravity so the hound stays on the floor
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0
		
	if not is_running:
		check_for_player()
		velocity.y = 0
	else:
		velocity.x = run_direction * speed
	
	elapsed += delta
	move_and_slide()
	
	if life_time > 0 and elapsed > life_time:
		print("cleared hound")
		queue_free()
		
func check_for_player() -> void:
	if not player:
		print("HOUND cant find player")
		return
	if player:
		var distance = global_position.distance_to(player.global_position)
		if distance < detection_range:
			start_running()
			
func start_running() -> void:
	is_running = true
	$HoundAnimatedSprite2D.play("run")
	$GrowlSFX.play()
	
	# determine direction from player position
	if player.global_position.x > global_position.x:
		run_direction = 1.0 # face right
		$HoundAnimatedSprite2D.flip_h = true
	else:
		run_direction = -1.0
		$HoundAnimatedSprite2D.flip_h = false
	
func _on_hound_hitbox_body_entered(body: Node2D) -> void:
	print("hound collided with player")
	queue_free()
