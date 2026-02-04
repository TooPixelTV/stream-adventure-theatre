extends PanelContainer
class_name CurrentTwitchPoll

const POLL_CHOICE_DISPLAY = preload("res://elements/current_twitch_poll/poll_choice_display/poll_choice_display.tscn")

var current_poll_id: String = ""
var choices_data: Array[Dictionary] = []
var total_votes: int = 0

@onready var poll_choices: VBoxContainer = %PollChoices
@onready var poll_title: Label = %PollTitle

func _ready() -> void:
	TwitchManager.poll_begin_listener.received.connect(_on_poll_begin)
	TwitchManager.poll_end_listener.received.connect(_on_poll_end)
	TwitchManager.poll_progress_listener.received.connect(_on_poll_progress)
	_update_display()

func _on_poll_begin(data: Dictionary) -> void:
	print("Poll begin")
	print(data)
	current_poll_id = data.id
	choices_data.clear()
	
	poll_title.text = data.title
	
	for choice: Dictionary in data.choices:
		choices_data.append({
			"id": choice.id,
			"title": choice.title,
			"votes": 0,
			"is_most_voted": false
		})
	
	_update_display()
	show()

func _on_poll_end(data: Dictionary) -> void:
	if data.id != current_poll_id:
		return
	
	current_poll_id = ""
	print("Poll end")
	print(data)
	
	poll_title.text = poll_title.text + " (Terminé)"
	
	var max_votes: int = 0
	for choice: Dictionary in data.choices:
		var found_index: int = choices_data.find_custom(
			func (e: Dictionary):
				return e.id == choice.id
		)
		
		if found_index >= 0:
			choices_data[found_index].votes = int(choice.votes)
			if max_votes < choice.votes:
				max_votes = choice.votes
	
	var most_voted_data: Array[Dictionary] = choices_data.filter(
		func (e: Dictionary):
			return e.votes == max_votes
	)
	
	if most_voted_data.size() > 0:
		var winning_vote: Dictionary = most_voted_data.pick_random()
		winning_vote.is_most_voted = true
	
	
	_update_display()

func _on_poll_progress(data: Dictionary) -> void:
	if data.id != current_poll_id:
		return
	print("Poll progress")
	print(data)
		
	for choice: Dictionary in data.choices:
		var found_index: int = choices_data.find_custom(
			func (e: Dictionary):
				return e.id == choice.id
		)
		
		if found_index >= 0:
			choices_data[found_index].votes = int(choice.votes)
		
	_update_display()

func _update_display() -> void:
	_update_total_votes()
	
	for child in poll_choices.get_children():
		child.queue_free()
	
	for data in choices_data:
		var instance: PollChoiceDisplay = POLL_CHOICE_DISPLAY.instantiate()
		instance.choice_text = data.title
		instance.choice_count = data.votes
		instance.total_votes = total_votes
		instance.is_most_voted = data.is_most_voted
		poll_choices.add_child(instance)

func _update_total_votes() -> void:
	total_votes = 0
	
	for data in choices_data:
		total_votes += data.votes
