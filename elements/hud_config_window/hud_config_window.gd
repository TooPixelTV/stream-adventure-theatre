extends Window
class_name HudConfigWindow

const HUD_CONFIG_ELEMENT = preload("res://elements/hud_config_window/hud_config_element.tscn")

@export var is_token_hud: bool = false:
	set (new_value):
		is_token_hud = new_value
		hud_data = HudData.get_saved_data(is_token_hud)
		_update_display()

@onready var elements_list: VBoxContainer = %ElementsList

var hud_data: HudData = HudData.new()

func _ready() -> void:
	hud_data = HudData.get_saved_data(is_token_hud)
	if is_token_hud:
		title = "Token HUD Config"
	else:
		title = "HUD Config"
	
	_update_display()
	show()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	for child in elements_list.get_children():
		child.queue_free()
	
	for element in hud_data.data:
		var instance: HudConfigElement = HUD_CONFIG_ELEMENT.instantiate()
		instance.hud_element = element
		instance.delete_element.connect(
			func ():
				hud_data.data.erase(element)
				_update_display()
		)
		elements_list.add_child(instance)

func _on_close_requested() -> void:
	HudData.save_data(hud_data, is_token_hud)
	if is_token_hud:
		GlobalEvents.token_hud_updated.emit()
	
	queue_free()

func _on_add_element_button_pressed() -> void:
	hud_data.data.append(HudElement.new())
	_update_display()
