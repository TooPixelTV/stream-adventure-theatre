extends Node

const MAX_PRESETS: int = 5
const DICE_SET_FOLDER = "user://dice_set/"

var default_preset: Array[DiceDef] = [DiceDef.new()]

func _ready() -> void:
	_ensure_folder()
	_ensure_presets()

func _ensure_folder():
	if not DirAccess.dir_exists_absolute(DICE_SET_FOLDER):
		var err = DirAccess.make_dir_absolute(DICE_SET_FOLDER)
		if err != OK:
			push_error("Impossible de créer le dossier \"%s\"" % [DICE_SET_FOLDER])

func _ensure_presets() -> void:
	for index in MAX_PRESETS:
		var preset_index: int = index + 1
		if not FileAccess.file_exists(get_preset_file(preset_index)):
			save_preset(str(preset_index), default_preset.duplicate(true))

func get_preset(preset_index: int) -> Array[DiceDef]:
	var preset_file_path: String = get_preset_file(preset_index)
	if FileAccess.file_exists(preset_file_path):
		return read_preset(str(preset_index))
	else:
		return default_preset.duplicate(true)

func get_preset_file(preset_index: int) -> String:
	return DICE_SET_FOLDER + str(preset_index) + '.diceset'

func get_presets() ->  Dictionary[String, Array]:
	var preset_list : Dictionary[String, Array] = {}
	for file in DirAccess.get_files_at(DICE_SET_FOLDER):
		if not file.ends_with('.diceset'):
			continue
		var preset_name := file.trim_suffix('.diceset')
		var diceset = read_preset(preset_name)
		preset_list[preset_name] = diceset
	return preset_list

func read_preset(preset_name):
	var config = ConfigFile.new()
	config.load(DICE_SET_FOLDER.path_join(preset_name + ".diceset"))
	var dice_set = config.get_value('default','dice_set')
	return dice_set

func save_preset(preset_name: String, dice_set: Array[DiceDef]):
	DirAccess.make_dir_recursive_absolute(DICE_SET_FOLDER)
	var config = ConfigFile.new()
	config.set_value('default','dice_set', dice_set)
	config.save(DICE_SET_FOLDER.path_join(preset_name + ".diceset"))

func delete_preset(preset_name: String):
	var diceset_file := DICE_SET_FOLDER.path_join(preset_name + ".diceset")
	var error := DirAccess.remove_absolute(diceset_file)
	if error:
		print(error_string(error))
