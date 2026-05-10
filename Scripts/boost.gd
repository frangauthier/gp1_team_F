extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

var player: Node2D = null

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("boost"):
		
		player = body
		
		player.boost(-600, 600)
		
		visible = false
		
		$CollisionShape2D.set_deferred("disabled", true)
		
		$Timer.start()

func _on_timer_timeout() -> void:
	if player and player.has_method("boost"):
		player.boost(-460, 400)
	
	queue_free()
