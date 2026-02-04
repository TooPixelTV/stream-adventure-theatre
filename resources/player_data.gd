extends Resource
class_name PlayerData

const DATA_PATH: String = "user://player_data.tres"

@export var notes: String = ""
@export var chance_command: String = "!chance"
@export var chance_trigger_threshold: int = 3
@export var chance_request_lifetime: float = 30

static func get_saved_data() -> PlayerData:
	if not FileAccess.file_exists(DATA_PATH):
		var new_data: PlayerData = PlayerData.new()
		ResourceSaver.save(new_data, DATA_PATH)
		return new_data
	else:
		return ResourceLoader.load(DATA_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)

static func save_data(element: PlayerData) -> void:
	ResourceSaver.save(element, DATA_PATH)
	ToolsDisplayer.hud_updated.emit()
