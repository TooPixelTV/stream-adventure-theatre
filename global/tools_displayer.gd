extends Node

signal change_background(image: Texture2D)
signal add_token(image: Texture2D)

signal state_changed

@warning_ignore("unused_signal")
signal hud_updated

const MIC_ICON = preload("res://assets/icons/Media_Microphone_Singing_Vocal_Concert.png")
const DELETE_ICON = preload("res://assets/icons/Software_Trashcan_Garbage_Bin_Rubbish_Delete_Erase_1.png")

const IMAGE_LOADER_WINDOW = preload("res://elements/image_loader_window/image_loader_window.tscn")
const DICE_CONFIG_WINDOW = preload("res://elements/dice_config_window/dice_config_window.tscn")
const HUD_CONFIG_WINDOW = preload("res://elements/hud_config_window/hud_config_window.tscn")
const TWITCH_POLL_CREATOR_WINDOW = preload("res://elements/twitch_poll_creator_window/twitch_poll_creator_window.tscn")

var fullscreen: bool = false

# Mic dialog
var mic_dialog_enabled: bool = false:
	set (new_value):
		if mic_dialog_enabled == new_value:
			return
		
		mic_dialog_enabled = new_value
		if mic_dialog_enabled:
			_set_cursor_icon(MIC_ICON)
		else:
			_set_cursor_icon()
			set_mic_dialog_token(null)
		state_changed.emit()
var current_mic_dialog_token: Token = null

# Token delete
var token_delete_enabled: bool = false:
	set (new_value):
		if token_delete_enabled == new_value:
			return
		
		token_delete_enabled = new_value
		if token_delete_enabled:
			_set_cursor_icon(DELETE_ICON)
		else:
			_set_cursor_icon()
		state_changed.emit()

func _input(event: InputEvent) -> void:
	if not GlobalConfig.app_state.notes_displayed\
		and not PauseMenu.displayed:
		if event.is_action_pressed("open_background_loader"):
			open_image_loaded(VoiceGeneration.ImageGenerationType.BACKGROUND)
		if event.is_action_pressed("open_token_loader"):
			open_image_loaded(VoiceGeneration.ImageGenerationType.TOKEN)
		if event.is_action_pressed("open_dice_presets"):
			open_dice_presets()
		if event.is_action_pressed("open_hud_config"):
			open_hud_config()
		if event.is_action_pressed("open_token_hud_config"):
			open_hud_config(true)
		if event.is_action_pressed("open_twitch_poll_creator"):
			open_poll_creator()
		if event.is_action_pressed("toggle_fullscreen"):
			fullscreen = not fullscreen
			toggle_fullscreen()
		if event.is_action_pressed("toggle_token_mic_dialog"):
			toggle_token_mic_dialog()

func toggle_fullscreen():
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func toggle_token_mic_dialog() -> void:
	mic_dialog_enabled = not mic_dialog_enabled

func set_mic_dialog_token(token: Token) -> void:
	if current_mic_dialog_token != null:
		current_mic_dialog_token.token_talk_animation(-80.0)
	
	if token != null and current_mic_dialog_token != token:
		current_mic_dialog_token = token
	else:
		current_mic_dialog_token = null

func open_image_loaded(type: VoiceGeneration.ImageGenerationType) -> void:
	for child in get_children():
		if child is ImageLoaderWindow:
			return
	
	var instance: ImageLoaderWindow = IMAGE_LOADER_WINDOW.instantiate()
	instance.image_type = type
	instance.load_image.connect(
		func (image: Texture2D):
			if type == VoiceGeneration.ImageGenerationType.BACKGROUND:
				change_background.emit(image)
			else:
				add_token.emit(image)
			
			instance.queue_free()
			,
		CONNECT_ONE_SHOT
	)
	add_child(instance)

func open_dice_presets() -> void:
	for child in get_children():
		if child is DiceConfigWindow:
			return
	
	var instance: DiceConfigWindow = DICE_CONFIG_WINDOW.instantiate()
	add_child(instance)

func open_hud_config(is_token_hud: bool = false) -> void:
	for child in get_children():
		if child is HudConfigWindow:
			return
	
	var instance: HudConfigWindow = HUD_CONFIG_WINDOW.instantiate()
	instance.is_token_hud = is_token_hud
	add_child(instance)
	
func open_poll_creator() -> void:
	for child in get_children():
		if child is TwitchPollCreatorWindow:
			return
	
	var instance: TwitchPollCreatorWindow = TWITCH_POLL_CREATOR_WINDOW.instantiate()
	add_child(instance)
	await get_tree().process_frame
	instance.poll_title_input.grab_focus()

func _set_cursor_icon(icon: Texture2D = null) -> void:
	if icon != null:
		var scale: int = 3
		var img = icon.get_image()
		img.resize(img.get_width() * scale, img.get_height() * scale)
		
		Input.set_custom_mouse_cursor(img)
	else:
		Input.set_custom_mouse_cursor(null)

func reset_tools() -> void:
	mic_dialog_enabled = false
	token_delete_enabled = false
