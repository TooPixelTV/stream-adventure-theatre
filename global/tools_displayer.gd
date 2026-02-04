extends Node

signal change_background(image: Texture2D)
signal add_token(image: Texture2D)

@warning_ignore("unused_signal")
signal hud_updated

const IMAGE_LOADER_WINDOW = preload("res://elements/image_loader_window/image_loader_window.tscn")
const DICE_CONFIG_WINDOW = preload("res://elements/dice_config_window/dice_config_window.tscn")
const HUD_CONFIG_WINDOW = preload("res://elements/hud_config_window/hud_config_window.tscn")
const TWITCH_POLL_CREATOR_WINDOW = preload("res://elements/twitch_poll_creator_window/twitch_poll_creator_window.tscn")

var fullscreen: bool = false

func _input(event: InputEvent) -> void:
	if not GlobalConfig.app_state.notes_displayed:
		if event.is_action_pressed("open_background_loader"):
			_open_image_loaded(VoiceGeneration.ImageGenerationType.BACKGROUND)
		if event.is_action_pressed("open_token_loader"):
			_open_image_loaded(VoiceGeneration.ImageGenerationType.TOKEN)
		if event.is_action_pressed("open_dice_presets"):
			_open_dice_presets()
		if event.is_action_pressed("open_hud_config"):
			_open_hud_config()
		if event.is_action_pressed("open_token_hud_config"):
			_open_hud_config(true)
		if event.is_action_pressed("open_twitch_poll_creator"):
			_open_poll_creator()
		if event.is_action_pressed("toggle_fullscreen"):
			fullscreen = not fullscreen
			toggle_fullscreen()

func toggle_fullscreen():
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _open_image_loaded(type: VoiceGeneration.ImageGenerationType) -> void:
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

func _open_dice_presets() -> void:
	for child in get_children():
		if child is DiceConfigWindow:
			return
	
	var instance: DiceConfigWindow = DICE_CONFIG_WINDOW.instantiate()
	add_child(instance)

func _open_hud_config(is_token_hud: bool = false) -> void:
	for child in get_children():
		if child is HudConfigWindow:
			return
	
	var instance: HudConfigWindow = HUD_CONFIG_WINDOW.instantiate()
	instance.is_token_hud = is_token_hud
	add_child(instance)
	
func _open_poll_creator() -> void:
	for child in get_children():
		if child is TwitchPollCreatorWindow:
			return
	
	var instance: TwitchPollCreatorWindow = TWITCH_POLL_CREATOR_WINDOW.instantiate()
	add_child(instance)
	await get_tree().process_frame
	instance.poll_title_input.grab_focus()
