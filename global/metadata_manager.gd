extends Node

signal data_changed

const DATA_FILE: String = "user://metadata_data.tres"

@export var data: MetadataData = MetadataData.new()

func _ready() -> void:
	load_config()

func load_config() -> void:
	if not FileAccess.file_exists(DATA_FILE):
		save_config()
	
	data = ResourceLoader.load(
		DATA_FILE,
		"",
		ResourceLoader.CACHE_MODE_IGNORE
	)
	
	data.background_data.data_updated.connect(save_config)
	data.token_data.data_updated.connect(save_config)

func save_config() -> void:
	if FileAccess.file_exists(DATA_FILE):
		DirAccess.remove_absolute(DATA_FILE)
	
	var error = ResourceSaver.save(
		data,
		DATA_FILE
	)
	if error == OK:
		print("Metadatas sauvegardées !")
	else:
		print("Erreur lors de la sauvegarde des metadatas : ", error)
	
	data_changed.emit()
