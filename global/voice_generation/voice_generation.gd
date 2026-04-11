extends Node

signal on_image_generated(type: ImageGenerationType, texture: ImageTexture)

const RECORDINGS_FOLDER = "user://recordings/"
const BACKGROUND_GENERATION_FOLDER = "user://background-generation/"
const TOKEN_GENERATION_FOLDER = "user://token-generation/"
const uuid_util = preload('res://addons/uuid/uuid.gd')

enum ImageGenerationType {
	BACKGROUND,
	TOKEN
}

var effect: AudioEffectRecord
var recording

func _ready():
	_ensure_folders()
	
	on_image_generated.connect(save_image_to_user)
	
	var idx = AudioServer.get_bus_index("Mic")
	effect = AudioServer.get_bus_effect(idx, 0)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("record_mic_background"):
		start_record()
	elif event.is_action_released("record_mic_background"):
		var transcript: String = await stop_record_and_transcribe()
		print("Voice transcription : " + transcript)
		var illustration_style_prompt: String = ". Image dans le style des illustrations de donjon et dragons."
		if transcript:
			_generate_image(transcript + illustration_style_prompt, ImageGenerationType.BACKGROUND)
	#elif event.is_action_pressed("ui_down"):
		#read_last_recording()

func _ensure_folders():
	_ensure_folder(RECORDINGS_FOLDER)
	_ensure_folder(BACKGROUND_GENERATION_FOLDER)
	_ensure_folder(TOKEN_GENERATION_FOLDER)

func _ensure_folder(folder: String):
	if not DirAccess.dir_exists_absolute(folder):
		var err = DirAccess.make_dir_absolute(folder)
		if err != OK:
			push_error("Impossible de créer le dossier \"%s\"" % [folder])

func start_record() -> void:
	if not effect.is_recording_active():
		effect.set_recording_active(true)

func stop_record_and_transcribe():
	if effect.is_recording_active():
		recording = effect.get_recording()
		effect.set_recording_active(false)
		
		var file_path: String = RECORDINGS_FOLDER + uuid_util.v4() + ".wav"
		recording.save_to_wav(file_path)
		
		await get_tree().create_timer(0.1).timeout
		
		var result = await OpenaiManager.create_transcription(file_path)
		if result and not result.has("error") and result.text:
			return result.text
		
	return null

func _generate_image(prompt: String, type: ImageGenerationType) -> void:
	var image_size: String = "1024x1024"
	if type == ImageGenerationType.BACKGROUND:
		image_size = "1792x1024"
	
	print("Starting image generation... (\"%s\") [%s]" % [prompt, image_size])
	OpenaiManager.open_ai.dalle_response_completed.connect(
		func (texture: ImageTexture):
			if texture:
				on_image_generated.emit(
					type,
					texture
				)
			,
		CONNECT_ONE_SHOT

	)
	OpenaiManager.open_ai.prompt_dalle(prompt, image_size, "dall-e-3")

func read_last_recording() -> void:
	var audio_player: AudioStreamPlayer = AudioStreamPlayer.new()
	add_child(audio_player)
	await get_tree().process_frame
	audio_player.stream = recording
	#audio_player.finished.connect(
		#func ():
			#audio_player.queue_free()
			#,
		#CONNECT_ONE_SHOT
	#)
	audio_player.play()

func save_image_to_user(type: ImageGenerationType, texture: Texture2D) -> void:
	if texture == null:
		push_error("Texture null")
		return

	var image: Image = texture.get_image()
	if image == null:
		push_error("Impossible de récupérer l'image")
		return

	var folder_path: String = BACKGROUND_GENERATION_FOLDER
	if type == ImageGenerationType.TOKEN:
		folder_path = TOKEN_GENERATION_FOLDER
	
	var path := "%s%s.png" % [
		folder_path,
		uuid_util.v4()
	]
	
	var err := image.save_png(path)

	if err != OK:
		push_error("Erreur lors de la sauvegarde : %s" % err)
	else:
		print("Image sauvegardée :", path)

func load_textures_from_user_folder(type: ImageGenerationType) -> Array[Texture2D]:
	var textures: Array[Texture2D] = []

	var folder_path: String = BACKGROUND_GENERATION_FOLDER
	if type == ImageGenerationType.TOKEN:
		folder_path = TOKEN_GENERATION_FOLDER

	var dir := DirAccess.open(folder_path)
	if dir == null:
		push_error("Impossible d'ouvrir le dossier : " + folder_path)
		return textures

	dir.list_dir_begin()
	var file_name := dir.get_next()

	while file_name != "":
		if not dir.current_is_dir():
			var ext := file_name.get_extension().to_lower()
			if ext in ["png", "jpg", "jpeg", "webp"]:
				var full_path := folder_path + file_name

				var image := Image.new()
				var err := image.load(full_path)
				if err == OK:
					var texture := ImageTexture.create_from_image(image)
					texture.resource_name = file_name
					textures.append(texture)
				else:
					push_warning("Impossible de charger l'image : " + full_path)

		file_name = dir.get_next()

	dir.list_dir_end()
	return textures

func delete_image(type: ImageGenerationType, file_name: String) -> void:
	var file_path: String = BACKGROUND_GENERATION_FOLDER
	if type == ImageGenerationType.TOKEN:
		file_path = TOKEN_GENERATION_FOLDER
	
	file_path += "/" + file_name
	if FileAccess.file_exists(file_path):
		DirAccess.remove_absolute(file_path)
	
