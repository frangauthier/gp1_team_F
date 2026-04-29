extends Area2D

@export var speed = 300.0
@export var sway_amplitude = 48.0
@export var sway_frequency = 6.0
@export var life_time = 10.0

var direction = Vector2.ZERO
var launched = false
var t = 0.0
var elapsed = 0.0

func launch(target_position: Vector2) -> void:
	direction = (target_position - global_position).normalized()
	t = 0.0
	elapsed = 0.0
	launched = true
	set_physics_process(true)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_physics_process(false)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not launched:
		return
	t += delta
	elapsed += delta

	# moving forward
	var forward_movement = direction * speed * delta

	# perpendicular sway
	var perp = Vector2(-direction.y, direction.x)
	var sway_offset = perp * sin(t * sway_frequency) * sway_amplitude

	# movement + sway
	global_position += forward_movement + sway_offset * delta

	# make skull face movement
	rotation = direction.angle

	# lifetime to auto-free
	if life_time > 0 and elapsed > life_time:
		queue_free()
