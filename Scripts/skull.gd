extends Area2D


@export var speed = 300.0
@export var sway_amplitude = 30.0
@export var sway_frequency = 3.0
@export var life_time = 10.0


var direction = Vector2.ZERO
var launched = false
var t = 0.0
var elapsed = 0.0
var base_position = Vector2.ZERO
var player: Node2D = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process(false)
	$SkullAnimatedSprite2D.play("idle_left")

func launch(player_node: Node2D) -> void:
	player = player_node
	base_position = global_position
	direction = (player.global_position - global_position).normalized()
	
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
	print("skull collided with player")
	
	if body.is_in_group("player"):
		body.take_damage()
	
	# Scale the explosion to match the skull size
	$SkullAnimatedSprite2D.scale = Vector2(3.0, 3.0)
	# Modulate the sprite to red for the explosion
	$SkullAnimatedSprite2D.play("explode")
	$ExplodeSFX.play()
	launched = false
	set_process(false)
	await $SkullAnimatedSprite2D.animation_finished
	queue_free()
