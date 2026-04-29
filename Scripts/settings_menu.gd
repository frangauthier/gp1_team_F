extends CanvasLayer

@onready var master_slider = $OptionMenu/VBoxContainer/VBoxContainer2/MasterHBoxContainer/MasterSlider
@onready var music_slider = $OptionMenu/VBoxContainer/VBoxContainer2/MusicHBoxContainer2/MusicSlider
@onready var sfx_slider = $OptionMenu/VBoxContainer/VBoxContainer2/SFXHBoxContainer3/SFXSlider
@onready var language_image = $OptionMenu/VBoxContainer/LanguagesVBoxContainer/TextureRect
@onready var english_flag = preload("res://Assets/english.png")
@onready var french_flag = preload("res://Assets/french.png")



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SettingsManager.load_settings()
	
	var master = SettingsManager.get_setting("audio", "master")
	var music = SettingsManager.get_setting("audio", "music")
	var sfx = SettingsManager.get_setting("audio", "sfx")
	
	AudioManager.set_volume("Master", master)
	AudioManager.set_volume("Music", music)
	AudioManager.set_volume("SFX", sfx)
	
	master_slider.value = master * 100
	music_slider.value = music * 100
	sfx_slider.value = sfx * 100
	
	var current_language = SettingsManager.get_setting("graphics", "language")
	TranslationServer.set_locale(current_language)
	if current_language == "en":
		language_image.texture = english_flag
	else:
		language_image.texture = french_flag
	
	var fullscreen = SettingsManager.get_setting("graphics", "fullscreen")
	
	if fullscreen == null:
		fullscreen = false
	$OptionMenu/VBoxContainer/VBoxContainer2/CheckButton.button_pressed = fullscreen
	
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	$SFX.play()
	SettingsManager.save_game()
	$".".visible = false
	$"../main_menu_options".visible = true


func _on_master_slider_value_changed(value: float) -> void:
	AudioManager.set_volume("Master", value/100)
	SettingsManager.set_setting("audio", "master", value / 100)
	SettingsManager.save_settings()
	

func _on_music_slider_value_changed(value: float) -> void:
	AudioManager.set_volume("Music", value/100)
	SettingsManager.set_setting("audio", "music", value / 100)
	SettingsManager.save_settings()


func _on_sfx_slider_value_changed(value: float) -> void:
	AudioManager.set_volume("SFX", value/100)
	SettingsManager.set_setting("audio", "sfx", value / 100)
	SettingsManager.save_settings()


func _on_en_button_pressed() -> void:
	$SFX.play()
	language_image.texture = english_flag
	TranslationServer.set_locale("en")
	SettingsManager.set_setting("graphics", "language", "en")
	SettingsManager.save_settings()
	
func _on_fr_button_pressed() -> void:
	$SFX.play()
	language_image.texture = french_flag
	TranslationServer.set_locale("fr")
	SettingsManager.set_setting("graphics", "language", "fr")
	SettingsManager.save_settings()

func _on_check_button_toggled(pressed: bool) -> void:
	$SFX.play()
	if pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	SettingsManager.set_setting("graphics", "fullscreen", pressed)
	SettingsManager.save_settings()
