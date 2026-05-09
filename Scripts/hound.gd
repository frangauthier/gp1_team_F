extends CharacterBody2D

@export var speed = 400.0
@export var detection_range = 300.0
@export var gravity: float = 980.0

var player = null
var is_running = false
var run_direction = 0 # -1 = left, 1 = right
var is_dying = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# find player
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
	$HoundAnimatedSprite2D.play("idle")
	
	# Connect to visibility notifier
	if has_node("VisibleOnScreenNotifier2D"):
		$VisibleOnScreenNotifier2D.screen_exited.connect(_on_screen_exited)
	
	# Connect to animation finished signal
	$HoundAnimatedSprite2D.animation_finished.connect(_on_animation_finished)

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
	
	move_and_slide()
		
func check_for_player() -> void:
	if not player:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			player = players[0]
		else:
			print("HOUND cant find player")
			return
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
	if is_dying:
		return
	
	if body.is_in_group("player"):
		body.take_damage()
	
	print("hound collided with player")
	is_dying = true
	
	# Disable all collisions
	$HoundHitbox.monitoring = false
	collision_layer = 0
	collision_mask = 2
	
	$HoundAnimatedSprite2D.scale = Vector2(1.5, 1.5)
	# Modulate the sprite to red
	$HoundAnimatedSprite2D.modulate = Color.RED
	$HoundAnimatedSprite2D.play("death")
	$ExplodeSFX.play()
	
func _on_screen_exited() -> void:
	print("hound left screen, removing")
	queue_free()

func _on_animation_finished() -> void:
	if is_dying:
		queue_free()
