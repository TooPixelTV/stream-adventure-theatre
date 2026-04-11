@tool
extends Button
class_name ToolbarButton

@export var button_icon: Texture2D:
	set (new_value):
		button_icon = new_value
		_update_display()
@export var button_tooltip_text: String = "":
	set (new_value):
		button_tooltip_text = new_value
		_update_tooltip()
@export var button_input_name: String = "":
	set (new_value):
		button_input_name = new_value
		_update_tooltip()

@onready var icon_texture: TextureRect = %Icon

func _ready() -> void:
	_update_display()
	_update_tooltip()
	GlobalEvents.input_map_updated.connect(_update_tooltip)

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	icon_texture.texture = button_icon

func _update_tooltip() -> void:
	if not is_inside_tree():
		return
	
	tooltip_text = ""
	
	if button_tooltip_text.strip_edges().length() > 0:
		tooltip_text = tr(button_tooltip_text)
	if button_input_name.strip_edges().length() > 0:
		if tooltip_text.length() > 0:
			tooltip_text += " "
			var events = InputMap.action_get_events(button_input_name)
			if events.size() > 0:
				var event: InputEventKey = events[0]
				var key_code: Key = DisplayServer.keyboard_get_label_from_physical(event.physical_keycode)
				tooltip_text += "(%s)" % OS.get_keycode_string(key_code)
		
