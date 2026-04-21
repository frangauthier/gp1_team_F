extends Node

const BUS_MASTER = "Master"
const BUS_MUSIC = "Music"
const BUS_SFX = "SFX"

var volumes = {
	"master": 0.8,
	"music": 0.8,
	"sfx": 0.8,
}

func apply_volumes():
	var master_bus_index = AudioServer.get_bus_index(BUS_MASTER)
	AudioServer.set_bus_volume_db(master_bus_index, linear_to_db(volumes.master))
	var bus_music = AudioServer.get_bus_index(BUS_MUSIC)
	AudioServer.set_bus_volume_db(bus_music, linear_to_db(volumes.music))
	var bus_sfx = AudioServer.get_bus_index(BUS_SFX)
	AudioServer.set_bus_volume_db(bus_sfx, linear_to_db(volumes.sfx))
	
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	apply_volumes()

func set_volume(bus: String, value: float):
	volumes[bus.to_lower()] = clamp(value, 0, 1)
	apply_volumes()
