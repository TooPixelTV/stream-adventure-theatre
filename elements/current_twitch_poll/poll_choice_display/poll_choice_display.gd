extends HBoxContainer
class_name PollChoiceDisplay

@export var choice_text: String = "":
	set (new_value):
		choice_text = new_value
		_update_display()
@export var choice_count: int = 0:
	set (new_value):
		choice_count = new_value
		_update_display()
@export var total_votes: int = 0:
	set (new_value):
		total_votes = new_value
		_update_display()
@export var is_most_voted: bool = false:
	set (new_value):
		is_most_voted = new_value
		_update_display()
	
@onready var choice_text_label: Label = %ChoiceTextLabel
@onready var choice_count_label: Label = %ChoiceCountLabel
@onready var choice_progress_bar: ProgressBar = %ChoiceProgressBar

func _ready() -> void:
	_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	choice_text_label.text = choice_text
	choice_count_label.text = "(%s)" % str(choice_count)
	if total_votes == 0:
		choice_progress_bar.max_value = 100
	else:
		choice_progress_bar.max_value = total_votes
	choice_progress_bar.value = choice_count
	
	if is_most_voted:
		choice_text_label.add_theme_color_override("font_color", Color.WEB_GREEN)
	else:
		choice_text_label.add_theme_color_override("font_color", Color.WHITE)
