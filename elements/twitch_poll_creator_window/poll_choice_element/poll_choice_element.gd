extends HBoxContainer
class_name PollChoiceElement

@export var choice_index: int = 1:
	set (new_value):
		choice_index = new_value
		_update_display()

@onready var choice_text_input: LineEdit = %ChoiceTextInput
@onready var choice_index_label: Label = %ChoiceIndexLabel

func _ready() -> void:
	_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	choice_index_label.text = str(choice_index)

func get_text() -> String:
	return choice_text_input.text
