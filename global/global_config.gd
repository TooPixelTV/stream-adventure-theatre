extends Node

const CONFIG_FILE: String = "user://user-config.tres"

@warning_ignore("unused_signal")
signal config_changed

var data: ConfigData = ConfigData.new()
var app_state: AppState = AppState.new()

func _ready() -> void:
	load_config()

func load_config() -> void:
	if not FileAccess.file_exists(CONFIG_FILE):
		save_config()
	
	data = ResourceLoader.load(
		CONFIG_FILE,
		"",
		ResourceLoader.CACHE_MODE_IGNORE
	)

func save_config() -> void:
	if FileAccess.file_exists(CONFIG_FILE):
		DirAccess.remove_absolute(CONFIG_FILE)
	
	var error = ResourceSaver.save(
		data,
		CONFIG_FILE
	)
	if error == OK:
		print("Configuration sauvegardée !")
		return
	else:
		print("Erreur lors de la sauvegarde de la configuration : ", error)
	
	config_changed.emit()
