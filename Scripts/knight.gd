extends CharacterBody2D

signal health_changed(current_health)

var SPEED = 400.0
var JUMP_VELOCITY = -450.0

var health = 3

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
		var direction := Input.get_axis("ui_left", "ui_right")
		if direction:
			velocity.x = direction * SPEED
			
			if direction > 0:
				$Sprite2D.flip_h = false
			else:
				$Sprite2D.flip_h = true
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	update_state()
	move_and_slide()

func update_state():
	$AnimationTree["parameters/conditions/is_moving"] = is_moving()
	$AnimationTree["parameters/conditions/is_not_moving"] = not is_moving()
	$AnimationTree["parameters/conditions/is_grounded"] = is_on_floor()
	$AnimationTree["parameters/conditions/is_not_grounded"] = not is_on_floor()
	$AnimationTree["parameters/conditions/is_crouched"] = Input.is_action_pressed("ui_down") and is_on_floor()
	$AnimationTree["parameters/conditions/is_not_crouched"] = not is_crouching() and is_on_floor()
	$AnimationTree["parameters/conditions/is_attacking"] = Input.is_action_just_pressed("attack") and is_on_floor()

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
	if health == 3:
		return
	health = increase
	health_changed.emit(health)
	print(health)

func boost(jumping, speed):
	JUMP_VELOCITY = jumping
	SPEED = speed
	print(SPEED)
	print(JUMP_VELOCITY)
