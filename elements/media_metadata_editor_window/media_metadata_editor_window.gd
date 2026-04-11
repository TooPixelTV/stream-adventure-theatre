extends Window
class_name MediaMetadataEditorWindow

signal data_saved(data: MediaMetadata)

@export var data: MediaMetadata = MediaMetadata.new():
	set (new_value):
		data = new_value
		_update_display()

@onready var image_name_input: LineEdit = %ImageNameInput
@onready var image_tags_input: TextEdit = %ImageTagsInput

func _ready() -> void:
	_update_display()
	show()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	if data:
		image_name_input.text = data.image_name
		image_tags_input.text = ", ".join(data.image_tags)

func _on_image_name_input_text_changed(new_text: String) -> void:
	if data:
		data.image_name = new_text

func _on_save_button_pressed() -> void:
	if data:
		var text: String = image_tags_input.text
		var tags: Array[String] = []
		tags.assign(text.split(","))
		tags.assign(tags.map(
			func (tag: String):
				return tag.strip_edges()
		))
		data.image_tags = tags
	
	data_saved.emit(data)
	queue_free()

func _on_close_requested() -> void:
	queue_free()
