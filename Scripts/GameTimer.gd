extends Node

signal time_changed
signal time_up

var game_over_reason = ""

var total_time = 182.0
var current_time = total_time

var running = false


func _process(delta):

	if not running:
		return

	current_time -= delta

	if current_time < 0:
		current_time = 0

	time_changed.emit()

	if current_time <= 0:
		running = false
		time_up.emit()
		game_over_reason = "Time's Up"
		SceneManager.change_scene("res://Scenes/game_over_screen.tscn")


func start():
	running = true


func stop():
	running = false


func reset():
	current_time = total_time
	time_changed.emit()
