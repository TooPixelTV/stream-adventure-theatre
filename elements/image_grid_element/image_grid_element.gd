extends PanelContainer
class_name ImageGridElement

const MEDIA_METADATA_EDITOR_WINDOW = preload("res://elements/media_metadata_editor_window/media_metadata_editor_window.tscn")

signal element_selected(element: Texture2D)
signal element_deleted

@export var image_type: VoiceGeneration.ImageGenerationType = VoiceGeneration.ImageGenerationType.BACKGROUND
@export var image_file_name: String = ""

@export var image_texture: Texture2D:
	set (new_value):
		image_texture = new_value
		_update_display()

@export var selected: bool = false:
	set (new_value):
		selected = new_value
		_update_display()

@onready var image: TextureRect = %Image
@onready var context_menu: PopupMenu = %ContextMenu
@onready var metadata_icon: MarginContainer = %MetadataIcon

@onready var edit_metadata_button: Button = %EditMetadataButton
@onready var delete_button: Button = %DeleteButton

func _ready() -> void:
	_update_display()
	
	edit_metadata_button.pressed.connect(_on_edit_metadata_button_pressed)
	delete_button.pressed.connect(_on_delete_button_pressed)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			selected = not selected
			if selected:
				element_selected.emit(self)
			else:
				element_selected.emit(null)
		elif event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			#context_menu.position = event.global_position
			#context_menu.show()
			_on_edit_metadata_button_pressed()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	if image_texture:
		image.texture = image_texture
	
	if selected:
		set_border(5)
	else:
		set_border(0)
	
	metadata_icon.hide()
	var metadata: MediaMetadata = _get_metadata()
	if metadata != null:
		metadata_icon.show()
		metadata_icon.tooltip_text = "%s\nTags: %s" % [
			metadata.image_name,
			", ".join(metadata.image_tags)
		]

func set_border(width: int, color: Color = Color.DARK_RED):
	var style := StyleBoxFlat.new()
	style.border_width_left = width
	style.border_width_right = width
	style.border_width_top = width
	style.border_width_bottom = width
	style.border_color = color

	add_theme_stylebox_override("panel", style)

func _on_edit_metadata_button_pressed() -> void:
	for child in get_children():
		if child is MediaMetadataEditorWindow:
			child.show()
			child.popup_centered()
			child.grab_focus()
			return
	
	var instance: MediaMetadataEditorWindow = MEDIA_METADATA_EDITOR_WINDOW.instantiate()
	var data: MediaMetadata = _get_metadata()
	
	if data == null:
		data = MediaMetadata.new()
		data.file_name = image_file_name
	
	instance.data = data
	instance.data_saved.connect(_on_metadate_saved)
	add_child(instance)

func _get_metadata() -> MediaMetadata:
	var data: MediaMetadata = null
	if image_type == VoiceGeneration.ImageGenerationType.TOKEN:
		data = MetadataManager.data.token_data.find_by_file(image_file_name)
	else:
		data = MetadataManager.data.background_data.find_by_file(image_file_name)
	
	return data

func _on_metadate_saved(data: MediaMetadata) -> void:
	if not data:
		return
	
	var database: MetadataDatabase = null
	if image_type == VoiceGeneration.ImageGenerationType.BACKGROUND:
		database = MetadataManager.data.background_data
	else:
		database = MetadataManager.data.token_data
	
	if database:
		database.update_metadata(
			image_file_name,
			data.image_name,
			data.image_tags
		)

func _on_delete_button_pressed() -> void:
	if image_type == VoiceGeneration.ImageGenerationType.BACKGROUND:
		MetadataManager.data.background_data.delete_data(image_file_name)
	else:
		MetadataManager.data.token_data.delete_data(image_file_name)
	
	VoiceGeneration.delete_image(image_type, image_file_name)
	element_deleted.emit()
