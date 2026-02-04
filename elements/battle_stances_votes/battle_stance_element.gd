@tool
extends VBoxContainer
class_name BattleStanceElement

@export var command: String = "!0":
	set (new_value):
		command = new_value
		_update_display()
@export var stance_name: String = "":
	set (new_value):
		stance_name = new_value
		_update_display()
@export var stance_description: String = "":
	set (new_value):
		stance_description = new_value
		_update_display()
@export var vote_count: int = 0:
	set (new_value):
		vote_count = new_value
		_update_display()
@export var total_votes: int = 0:
	set (new_value):
		total_votes = new_value
		_update_display()

@onready var command_label: Label = %CommandLabel
@onready var stance_name_label: Label = %StanceNameLabel
@onready var stance_description_label: Label = %StanceDescriptionLabel
@onready var progress_bar: ProgressBar = %ProgressBar
@onready var vote_count_label: Label = %VoteCountLabel

func _ready() -> void:
	_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	command_label.text = command
	stance_name_label.text = stance_name
	stance_description_label.text = stance_description
	vote_count_label.text = "(%s)" % str(vote_count)
	progress_bar.value = vote_count
	progress_bar.max_value = total_votes
	if total_votes == 0:
		progress_bar.max_value = 100
