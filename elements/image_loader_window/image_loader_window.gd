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

@onready var image_grid: GridContainer = %ImageGrid
@onready var load_button: Button = %LoadButton

func _ready() -> void:
	_update_images_list()

func _update_images_list() -> void:
	if not is_inside_tree():
		return 
	
	for child in image_grid.get_children():
		child.queue_free()
	
	var images: Array[Texture2D] = VoiceGeneration.load_textures_from_user_folder(
		image_type
	)
	for image in images:
		var instance: ImageGridElement = IMAGE_GRID_ELEMENT.instantiate()
		instance.image_texture = image
		instance.selected = false
		instance.element_selected.connect(_on_element_selected)
		image_grid.add_child(instance)

func _on_element_selected(element: ImageGridElement) -> void:
	for child in image_grid.get_children():
		if child is ImageGridElement and child != element:
			child.selected = false
	
	if element:
		current_image = element.image_texture
	else:
		current_image = null

func _on_load_button_pressed() -> void:
	load_image.emit(current_image)

func _on_close_requested() -> void:
	queue_free()
