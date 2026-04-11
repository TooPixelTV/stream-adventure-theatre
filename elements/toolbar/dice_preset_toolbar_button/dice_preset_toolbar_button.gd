@tool
extends Button
class_name DicePresetToolbarButton

signal preset_pressed(preset_number: int)

@export var preset_number: int = 1:
	set (new_value):
		preset_number = new_value
		_update_display()

@onready var preset_number_label: Label = %PresetNumber

func _ready() -> void:
	_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	preset_number_label.text = str(preset_number)
	tooltip_text = "%s %s" % [
		tr("DICE_PRESET_BUTTON"),
		preset_number
	]

func _on_pressed() -> void:
	if preset_number < 1 or preset_number > 5:
		return
	
	preset_pressed.emit(preset_number)
