extends Node

@onready var open_ai: OpenAi = %OpenAi

func _ready() -> void:
	GlobalConfig.config_changed.connect(
		func ():
			open_ai.set_api(GlobalConfig.data.open_ai_api_key)
	)
	open_ai.set_api(GlobalConfig.data.open_ai_api_key)

func create_transcription(audiofile_path: String) -> Dictionary:
	var api_key = open_ai.get_api()
	if not api_key:
		return {}

	var file_bytes = _load_file_bytes(audiofile_path)
	if file_bytes.is_empty():
		return {}

	var boundary = "----GodotFormBoundary%s" % Time.get_ticks_usec()
	var body = _build_multipart_body(
		file_bytes,
		audiofile_path.get_file(),
		boundary
	)

	var http := HTTPRequest.new()
	add_child(http)

	var headers = [
		"Authorization: Bearer " + api_key,
		"Content-Type: multipart/form-data; boundary=%s" % boundary
	]

	var err = http.request_raw(
		"https://api.openai.com/v1/audio/transcriptions",
		headers,
		HTTPClient.Method.METHOD_POST,
		body
	)

	if err != OK:
		http.queue_free()
		return {}

	var result = await http.request_completed
	http.queue_free()

	var response_body: PackedByteArray = result[3]
	var text := response_body.get_string_from_utf8()
	return JSON.parse_string(text)

func _build_multipart_body(
	file_bytes: PackedByteArray,
	filename: String,
	boundary: String
) -> PackedByteArray:
	var body := PackedByteArray()

	# Champ model
	body.append_array(("--%s\r\n" % boundary).to_utf8_buffer())
	body.append_array("Content-Disposition: form-data; name=\"model\"\r\n\r\n".to_utf8_buffer())
	body.append_array("whisper-1\r\n".to_utf8_buffer())

	# Champ language
	body.append_array(("--%s\r\n" % boundary).to_utf8_buffer())
	body.append_array("Content-Disposition: form-data; name=\"language\"\r\n\r\n".to_utf8_buffer())
	body.append_array("fr\r\n".to_utf8_buffer())

	# Champ file
	body.append_array(("--%s\r\n" % boundary).to_utf8_buffer())
	body.append_array(
		("Content-Disposition: form-data; name=\"file\"; filename=\"%s\"\r\n" % filename)
		.to_utf8_buffer()
	)
	body.append_array("Content-Type: audio/mpeg\r\n\r\n".to_utf8_buffer())
	body.append_array(file_bytes)
	body.append_array("\r\n".to_utf8_buffer())

	# Fin
	body.append_array(("--%s--\r\n" % boundary).to_utf8_buffer())

	return body

func _load_file_bytes(path: String) -> PackedByteArray:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("Impossible d’ouvrir le fichier audio")
		return PackedByteArray()
	return file.get_buffer(file.get_length())
