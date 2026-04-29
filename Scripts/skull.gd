extends Area2D


@export var speed = 300.0
@export var sway_amplitude = 48.0
@export var sway_frequency = 6.0
@export var life_time = 10.0
@export var homing_strength = 0.05

var direction = Vector2.ZERO
var launched = false
var t = 0.0
var elapsed = 0.0
var base_position = Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process(false)
	$SkullSprite.play("idle_left")

func launch(player_position: Vector2) -> void:
	base_position = global_position
	direction = (player_position - global_position).normalized()
	t = 0.0
	elapsed = 0.0
	launched = true
	set_process(true)
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not launched:
		return
	
	t += delta
	elapsed += delta

	# find player position
	var player = $"../../Knight"
	if player and homing_strength > 0:
		var desired_direction = (player.global_position - base_position).normalized()
		direction = direction.lerp(desired_direction, homing_strength)

	# moving forward
	base_position += direction * speed * delta

	# perpendicular sway
	var perp = Vector2(-direction.y, direction.x)
	var oscillation = sin(t * sway_frequency) * sway_amplitude
	var sway_offset = perp * oscillation

	# movement + sway
	global_position = base_position + sway_offset

	# lifetime to auto-free
	if life_time > 0 and elapsed > life_time:
		queue_free()


func _on_body_entered(body: CharacterBody2D) -> void:
	print("collided with player")
	queue_free()
