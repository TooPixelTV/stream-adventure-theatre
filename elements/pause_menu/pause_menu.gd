extends CanvasLayer

const INPUT_REMAP_WINDOW = preload("res://elements/input_remap_window/input_remap_window.tscn")

var displayed: bool = false:
	set (new_value):
		displayed = new_value
		if is_inside_tree():
			if displayed:
				animation_player.play("display")
				_update_display()
			else:
				animation_player.play_backwards("display")

@onready var animation_player: AnimationPlayer = %AnimationPlayer

# Menu sections
@onready var main_menu: VBoxContainer = %MainMenu
@onready var game_settings: ScrollContainer = %GameSettings

# Game Settings
@onready var open_ai_api_key_input: LineEdit = %OpenAiApiKeyInput
@onready var audio_input_select: OptionButton = %AudioInputSelect
@onready var external_toolbar_input: CheckButton = %ExternalToolbarInput

func _ready() -> void:
	_on_back_button_pressed()
	_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	open_ai_api_key_input.text = GlobalConfig.data.open_ai_api_key
	external_toolbar_input.button_pressed = GlobalConfig.data.external_toolbar
	
	while audio_input_select.item_count > 0:
		audio_input_select.remove_item(0)
	
	var devices = AudioServer.get_input_device_list()
	
	for device in devices:
		audio_input_select.add_item(device)
	
	var current_device_index: int = devices.find(GlobalConfig.data.audio_input)
	if current_device_index < 0:
		var current_device = AudioServer.input_device
		current_device_index = devices.find(current_device)
		GlobalConfig.data.audio_input = current_device
	
	audio_input_select.select(current_device_index)
	
	GlobalConfig.save_config()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		displayed = not displayed

func _on_continue_button_pressed() -> void:
	displayed = false

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_back_button_pressed() -> void:
	_hide_all_menu_sections()
	main_menu.show()

func _on_settings_button_pressed() -> void:
	_hide_all_menu_sections()
	game_settings.show()

func _hide_all_menu_sections() -> void:
	main_menu.hide()
	game_settings.hide()

func _on_open_ai_api_key_input_text_changed(new_text: String) -> void:
	GlobalConfig.data.open_ai_api_key = new_text
	GlobalConfig.save_config()

func _on_input_remap_button_pressed() -> void:
	for child in get_children():
		if child is InputRemapWindow:
			child.popup_centered()
			child.grab_focus()
			return
	
	var instance: InputRemapWindow = INPUT_REMAP_WINDOW.instantiate()
	add_child(instance)

func _on_audio_input_select_item_selected(index: int) -> void:
	var selected_device = audio_input_select.get_item_text(index)
	AudioServer.input_device = selected_device
	print("Périphérique audio input changé vers :", selected_device)
	GlobalConfig.data.audio_input = selected_device
	GlobalConfig.save_config()

func _on_external_toolbar_input_toggled(toggled_on: bool) -> void:
	GlobalConfig.data.external_toolbar = toggled_on
	GlobalConfig.save_config()
