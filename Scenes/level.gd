extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("hide"):
		$UI/CanvasLayer.visible = !$UI/CanvasLayer.visible 
	if Input.is_action_just_pressed("ui_right") or Input.is_action_just_pressed("ui_left"):
		# animate skull
		$AnimatedSprites/skull.play("idle_left")
		var skull_tween = create_tween()
		skull_tween.tween_property($AnimatedSprites/skull, "position", $AnimatedSprites/skull.position + Vector2(-1000,0),5)
	
	# animate chicken
	if Input.is_action_just_pressed("attack"):
		$AnimatedSprites/chicken.play("move_left")
		var chicken_tween = create_tween()
		chicken_tween.tween_property($AnimatedSprites/chicken, "position", $AnimatedSprites/chicken.position + Vector2(2000,0),15)
