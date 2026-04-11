extends Window
class_name TwitchPollCreatorWindow

const DEFAULT_POLL_DURATION: int = 40

@onready var poll_title_input: LineEdit = %PollTitleInput
@onready var choices: VBoxContainer = %Choices
@onready var poll_duration_input: LineEdit = %PollDurationInput

func _ready() -> void:
	show()

func _on_start_poll_button_pressed() -> void:
	var poll_title: String = poll_title_input.text.strip_edges()
	var choices_texts: Array[String] = _get_choices()
	var poll_duration: int = DEFAULT_POLL_DURATION
	if poll_duration_input.text.is_valid_int():
		poll_duration = int(poll_duration_input.text)
	
	if poll_title.length() > 0 and choices_texts.size() >= 2 and choices_texts.size() <= 5:
		TwitchManager.twitch_service.poll(
			poll_title,
			choices_texts,
			poll_duration
		)
		queue_free()

func _get_choices() -> Array[String]:
	var result: Array[String] = []
	
	for child in choices.get_children():
		if child is PollChoiceElement:
			var text: String = child.get_text().strip_edges()
			if text.length() > 0:
				result.append(text)
	
	return result

func _on_close_requested() -> void:
	queue_free()
