extends Control

@onready var heart1 = $CanvasLayer/HeartsMarginContainer/HeartHBoxContainer/Heart1
@onready var heart2 = $CanvasLayer/HeartsMarginContainer/HeartHBoxContainer/Heart2
@onready var heart3 = $CanvasLayer/HeartsMarginContainer/HeartHBoxContainer/Heart3
@onready var timer_label = $CanvasLayer/TimeMarginContainer/HBoxContainer/TimeLabel
@onready var time_remaining_label = $CanvasLayer/TimeMarginContainer/HBoxContainer/TimeRemainingLabel

var hearts = []
var knight

func _ready() -> void:
	
	GameTimer.time_changed.connect(update_timer_label)
	update_timer_label()
	update_translations()

	hearts = [
		heart1,
		heart2,
		heart3
	]

	# Find the knight in THIS level by searching from the parent
	# get_parent() returns the level scene that contains this UI
	var level = get_parent()
	
	print("UI _ready() - Level: ", level)
	
	# Search for knight in this level specifically
	if level.has_node("Knight"):
		knight = level.get_node("Knight")
	else:
		# Fallback to searching by group, but only in the parent level
		knight = _find_node_in_group(level, "player")
	
	print("UI _ready() - Found knight: ", knight)
	
	if knight:
		print("Connecting signal from knight with health: ", PlayerData.health)
		if not knight.health_changed.is_connected(update_hearts):
			knight.health_changed.connect(update_hearts)
			print("Signal connected successfully")
	else:
		print("ERROR: Knight not found in UI _ready()!")

	update_hearts()


func _find_node_in_group(node: Node, group: String) -> Node:
	if node.is_in_group(group):
		return node
	
	for child in node.get_children():
		var result = _find_node_in_group(child, group)
		if result:
			return result
	
	return null


func update_hearts() -> void:

	if knight == null:
		print("ERROR in update_hearts: knight is null!")
		return

	print("update_hearts called: PlayerData.health = ", PlayerData.health)
	for i in range(hearts.size()):
		hearts[i].visible = i < PlayerData.health
		print("  Heart ", i, " visible: ", hearts[i].visible)

func update_translations() -> void:
	time_remaining_label.text = tr("TIME REMAINING") + ":"

func update_timer_label():

	var minutes = int(GameTimer.current_time) / 60
	var seconds = int(GameTimer.current_time) % 60

	timer_label.text = "%02d:%02d" % [minutes, seconds]
