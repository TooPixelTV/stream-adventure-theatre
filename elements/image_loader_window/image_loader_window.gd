extends Window
class_name ImageLoaderWindow

signal load_image(image: Texture2D)

const IMAGE_GRID_ELEMENT = preload("res://elements/image_grid_element/image_grid_element.tscn")

@export var image_type: VoiceGeneration.ImageGenerationType = VoiceGeneration.ImageGenerationType.BACKGROUND:
	set (new_value):
		image_type = new_value
		_update_images_list()

@export var current_image: Texture2D = null:
	set (new_value):
		current_image = new_value
@export var only_no_tags: bool = false:
	set (new_value):
		only_no_tags = new_value
		_update_images_list()

@onready var image_grid: GridContainer = %ImageGrid
@onready var load_button: Button = %LoadButton
@onready var filter_input: LineEdit = %FilterInput
@onready var delete_button: Button = %DeleteButton

var filtered_media: Array[MediaMetadata] = []

func _ready() -> void:
	if image_type == VoiceGeneration.ImageGenerationType.TOKEN:
		title = "Token loader"
	else:
		title = "Background loader"
	
	_on_filter_input_text_changed("")
	delete_button.hide()
	show()

func _update_images_list() -> void:
	if not is_inside_tree():
		return 
	
	for child in image_grid.get_children():
		child.queue_free()
	
	var images: Array[Texture2D] = VoiceGeneration.load_textures_from_user_folder(
		image_type
	)
	for image in images:
		var is_filtering: bool = not filter_input.text.is_empty()
		
		if is_filtering and not image_has_metadata(image.resource_name):
			continue
		
		if only_no_tags:
			if image_has_metadata(image.resource_name):
				continue
		
		var found_index: int = filtered_media.find_custom(
			func (e: MediaMetadata):
				return e.file_name == image.resource_name
		)
		
		if is_filtering and found_index < 0:
			continue
		
		var instance: ImageGridElement = IMAGE_GRID_ELEMENT.instantiate()
		instance.image_type = image_type
		instance.image_file_name = image.resource_name
		instance.image_texture = image
		instance.selected = false
		instance.element_selected.connect(_on_element_selected)
		instance.element_deleted.connect(_update_images_list)
		image_grid.add_child(instance)

func _on_element_selected(element: ImageGridElement) -> void:
	for child in image_grid.get_children():
		if child is ImageGridElement and child != element:
			child.selected = false
	
	if element:
		current_image = element.image_texture
		delete_button.show()
	else:
		current_image = null
		delete_button.hide()

func _on_load_button_pressed() -> void:
	load_image.emit(current_image)

func _on_close_requested() -> void:
	queue_free()

func image_has_metadata(file_name: String) -> bool:
	var database: MetadataDatabase = null
	if image_type == VoiceGeneration.ImageGenerationType.BACKGROUND:
		database = MetadataManager.data.background_data
	else:
		database = MetadataManager.data.token_data
	
	if not database:
		return false
	
	return database.has_file(file_name)

func _on_filter_input_text_changed(new_text: String) -> void:
	var database: MetadataDatabase = null
	if image_type == VoiceGeneration.ImageGenerationType.BACKGROUND:
		database = MetadataManager.data.background_data
	else:
		database = MetadataManager.data.token_data
	
	if not database:
		return
	
	if new_text.length() == 0:
		filtered_media = database.data
	else:
		filtered_media = database.filter_data(new_text)
	
	_update_images_list()

func _on_delete_button_pressed() -> void:
	if current_image == null:
		return
	
	if image_type == VoiceGeneration.ImageGenerationType.BACKGROUND:
		MetadataManager.data.background_data.delete_data(current_image.resource_name)
	else:
		MetadataManager.data.token_data.delete_data(current_image.resource_name)
	
	VoiceGeneration.delete_image(image_type, current_image.resource_name)
	_update_images_list()

func _on_only_no_tags_button_toggled(toggled_on: bool) -> void:
	only_no_tags = toggled_on
