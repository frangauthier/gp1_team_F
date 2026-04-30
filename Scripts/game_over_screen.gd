extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_retry_button_pressed() -> void:
	SceneManager.change_scene("res://Scenes/tutorial.tscn")


func _on_back_button_pressed() -> void:
	SceneManager.change_scene("res://Scenes/main_menu.tscn")
