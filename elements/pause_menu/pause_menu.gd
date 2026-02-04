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

func _ready() -> void:
	_on_back_button_pressed()
	_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	open_ai_api_key_input.text = GlobalConfig.data.open_ai_api_key
	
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
