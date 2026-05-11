extends CharacterBody2D

@export var footstep_sfx: AudioStream

@onready var sfx_player = $FootstepPlayer

signal health_changed

var SPEED = 400.0
var JUMP_VELOCITY = -460.0
const FOOTSTEP_INTERVAL = 0.45  # Time between footsteps in seconds

var footstep_timer = 0.0
var last_damage_time = 0.0
var damage_cooldown = 0.5  # Prevent damage every frame


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# get the current state from animation tree
	var playback  = $AnimationTree.get("parameters/playback")
	var current_node = playback.get_current_node()
	
	# which states should prevent moving
	var locked_state = ["attack", "crouch"]
	
	if current_node not in locked_state:
		# Handle jump only if not attacking, or crouching
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = JUMP_VELOCITY
		
		# handle direction under the same conditions as jump
		# Prevent movement when crouching
		if not is_crouching():
			var direction := Input.get_axis("ui_left", "ui_right")
			if direction:
				velocity.x = direction * SPEED
				
				if direction > 0:
					$Sprite2D.flip_h = false
				else:
					$Sprite2D.flip_h = true
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
		else:
			# Stop horizontal movement when crouching
			velocity.x = move_toward(velocity.x, 0, SPEED)

	update_state()
	
	# Handle footstep sound timer
	if is_moving():
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			play_footstep()
			footstep_timer = FOOTSTEP_INTERVAL
	else:
		footstep_timer = 0.0  # Reset timer when not moving
	
	move_and_slide()


func update_state():
	$AnimationTree["parameters/conditions/is_moving"] = is_moving()
	$AnimationTree["parameters/conditions/is_not_moving"] = not is_moving()
	$AnimationTree["parameters/conditions/is_grounded"] = is_on_floor()
	$AnimationTree["parameters/conditions/is_not_grounded"] = not is_on_floor()
	$AnimationTree["parameters/conditions/is_crouched"] = Input.is_action_pressed("ui_down") and is_on_floor()
	$AnimationTree["parameters/conditions/is_not_crouched"] = not is_crouching() and is_on_floor()
	$AnimationTree["parameters/conditions/is_attacking"] = Input.is_action_just_pressed("attack") and is_on_floor()

func play_footstep():
	# only play if on the ground and moving
	if is_on_floor() and footstep_sfx != null:
		sfx_player.stream = footstep_sfx
		sfx_player.play()

func is_moving() -> bool:
	if is_on_floor() and abs(velocity.x) > 0.05:
		return true
	else:
		return false

func is_crouching() -> bool:
	if Input.is_action_pressed("ui_down"):
		return true
	else:
		return false
		
func heal(increase):
	PlayerData.health += increase
	
	if PlayerData.health > PlayerData.max_health:
		PlayerData.health = PlayerData.max_health
	
	health_changed.emit()
	print(PlayerData.health)

func take_damage():
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - last_damage_time >= damage_cooldown:
		PlayerData.health -= 1
		print("Player took damage! Health: ", PlayerData.health)
		print("Emitting health_changed signal...")
		health_changed.emit()
		last_damage_time = current_time
		
		if PlayerData.health <= 0:
			print("Player is dead!")
			GameTimer.stop()
			GameTimer.game_over_reason = "OUT OF LIVES"
			SceneManager.change_scene("res://Scenes/game_over_screen.tscn")

func boost(jumping, speed):
	JUMP_VELOCITY = jumping
	SPEED = speed
	print(SPEED)
	print(JUMP_VELOCITY)
