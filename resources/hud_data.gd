extends Resource
class_name HudData

const MAIN_HUD_DATA_PATH: String = "user://hud_data.tres"
const TOKEN_HUD_DATA_PATH: String = "user://token_hud_data.tres"

@export var data: Array[HudElement] = []

func has_element(label: String) -> bool:
	var found_index: int = data.find_custom(
		func (e: HudElement):
			return e.label == label
	)
	return found_index >= 0

func get_element(label: String) -> HudElement:
	var found_index: int = data.find_custom(
		func (e: HudElement):
			return e.label == label
	)
	if found_index >= 0:
		return data[found_index]
	
	return null

static func get_saved_data(is_token_hud: bool = false) -> HudData:
	var filepath: String = MAIN_HUD_DATA_PATH
	if is_token_hud:
		filepath = TOKEN_HUD_DATA_PATH
	
	if not FileAccess.file_exists(filepath):
		var new_data: HudData = HudData.new()
		ResourceSaver.save(new_data, filepath)
		return new_data
	else:
		return ResourceLoader.load(filepath, "", ResourceLoader.CACHE_MODE_IGNORE)

static func save_data(element: HudData, is_token_hud: bool = false) -> void:
	var filepath: String = MAIN_HUD_DATA_PATH
	if is_token_hud:
		filepath = TOKEN_HUD_DATA_PATH
	
	ResourceSaver.save(element, filepath)
	ToolsDisplayer.hud_updated.emit()
