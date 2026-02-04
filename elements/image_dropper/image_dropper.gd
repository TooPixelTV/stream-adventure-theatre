extends Control

@onready var image_drop_choice_window: Window = %ImageDropChoiceWindow

var dropped_image: ImageTexture = null

func _ready() -> void:
	get_tree().root.files_dropped.connect(_on_files_dropped)

func _on_files_dropped(files: PackedStringArray) -> void:
	if image_drop_choice_window.visible:
		return 
	
	var path = files[0]
	
	var image = Image.new()
	var err = image.load(path)
	
	if err == OK:
		var image_texture = ImageTexture.new()
		image_texture.set_image(image)
		dropped_image = image_texture
		image_drop_choice_window.show()

func _on_image_drop_choice_window_close_requested() -> void:
	image_drop_choice_window.hide()
	dropped_image = null

func _on_background_button_pressed() -> void:
	if dropped_image == null:
		return
	
	VoiceGeneration.save_image_to_user(
		VoiceGeneration.ImageGenerationType.BACKGROUND,
		dropped_image
	)
	ToolsDisplayer.change_background.emit(dropped_image)
	_on_image_drop_choice_window_close_requested()

func _on_token_button_pressed() -> void:
	if dropped_image == null:
		return
	
	VoiceGeneration.save_image_to_user(
		VoiceGeneration.ImageGenerationType.TOKEN,
		dropped_image
	)
	ToolsDisplayer.add_token.emit(dropped_image)
	_on_image_drop_choice_window_close_requested()
