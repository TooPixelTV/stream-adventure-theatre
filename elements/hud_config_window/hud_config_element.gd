extends HBoxContainer
class_name HudConfigElement

signal delete_element()

@onready var label_input: LineEdit = %LabelInput

@export var hud_element: HudElement = HudElement.new():
	set (new_value):
		hud_element = new_value
		_update_display()

func _ready() -> void:
	_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	label_input.text = hud_element.label

func _on_label_input_text_changed(new_text: String) -> void:
	hud_element.label = new_text

func _on_delete_button_pressed() -> void:
	delete_element.emit()
