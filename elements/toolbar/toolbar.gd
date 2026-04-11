extends MarginContainer
class_name Toolbar

signal notes_toggled
signal history_toggled
signal combat_mode_toggled
signal dice_preset_pressed(preset_number: int)

@onready var token_talk_button: ToolbarButton = %TokenTalkButton
@onready var token_delete_button: ToolbarButton = %TokenDeleteButton
@onready var toggle_twitch_poll_button: ToolbarButton = %ToggleTwitchPollButton
@onready var background_talk_generation_button: ToolbarButton = %BackgroundTalkGenerationButton

func _ready() -> void:
	ToolsDisplayer.state_changed.connect(
		func ():
			token_talk_button.set_pressed_no_signal(ToolsDisplayer.mic_dialog_enabled)
			token_delete_button.set_pressed_no_signal(ToolsDisplayer.token_delete_enabled)
	)
	
	_update_talk_generation_button()
	GlobalConfig.config_changed.connect(_update_talk_generation_button)
	
	GlobalEvents.display_twitch_poll.connect(
		func (displayed: bool):
			toggle_twitch_poll_button.button_pressed = displayed
	)

func _update_talk_generation_button() -> void:
	background_talk_generation_button.hide()
	if GlobalConfig.data.open_ai_api_key.strip_edges().length() > 0:
		background_talk_generation_button.show()

func _on_token_talk_button_toggled(toggled_on: bool) -> void:
	ToolsDisplayer.reset_tools()
	ToolsDisplayer.mic_dialog_enabled = toggled_on

func _on_token_delete_button_toggled(toggled_on: bool) -> void:
	ToolsDisplayer.reset_tools()
	ToolsDisplayer.token_delete_enabled = toggled_on

func _on_background_gallery_button_pressed() -> void:
	ToolsDisplayer.open_image_loaded(VoiceGeneration.ImageGenerationType.BACKGROUND)

func _on_token_gallery_button_pressed() -> void:
	ToolsDisplayer.open_image_loaded(VoiceGeneration.ImageGenerationType.TOKEN)

func _on_hud_config_button_pressed() -> void:
	ToolsDisplayer.open_hud_config()

func _on_token_hud_config_button_pressed() -> void:
	ToolsDisplayer.open_hud_config(true)

func _on_dice_config_button_pressed() -> void:
	ToolsDisplayer.open_dice_presets()

func _on_twitch_poll_button_pressed() -> void:
	ToolsDisplayer.open_poll_creator()

func _on_toggle_notes_button_pressed() -> void:
	notes_toggled.emit()

func _on_toggle_roll_history_button_pressed() -> void:
	history_toggled.emit()

func _on_dice_preset_pressed(preset_number: int) -> void:
	dice_preset_pressed.emit(preset_number)

func _on_toggle_fight_mode_button_pressed() -> void:
	combat_mode_toggled.emit()

func _on_toggle_twitch_poll_button_toggled(toggled_on: bool) -> void:
	GlobalEvents.display_twitch_poll.emit(toggled_on)

func _on_background_talk_generation_button_button_down() -> void:
	VoiceGeneration.start_record()

func _on_background_talk_generation_button_button_up() -> void:
	VoiceGeneration.stop_record_and_transcribe()

func _on_game_over_button_pressed() -> void:
	GlobalEvents.display_game_over.emit()
