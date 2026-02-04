extends HBoxContainer
class_name HudDisplayElement

signal element_updated

@export var hud_element: HudElement = HudElement.new():
	set (new_value):
		hud_element = new_value
		_update_display()

@onready var label: Label = %Label
@onready var value: Label = %Value

func _ready() -> void:
	_update_display()

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			hud_element.current_value += 1
			element_updated.emit()
			_update_display()
		elif event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			hud_element.current_value -= 1
			element_updated.emit()
			_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	label.text = hud_element.label
	value.text = str(hud_element.current_value)
