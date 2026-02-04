extends Node

const DEFAULT_CHANCE_COMMAND: String = "!chance"
const DEFAULT_TRIGGER_THRESHOLD: int = 3
const DEFAULT_REQUEST_LIFETIME: float = 30.0

var chance_requests: Array[ChanceRequestBean] = []
var player_data: PlayerData = PlayerData.new()

@onready var chance_config_window: Window = %ChanceConfigWindow
@onready var message_command_input: LineEdit = %MessageCommandInput
@onready var message_count_input: LineEdit = %MessageCountInput
@onready var message_lifetime_input: LineEdit = %MessageLifetimeInput
@onready var chance_request_animation: AnimationPlayer = %ChanceRequestAnimation
@onready var chance_sound: AudioStreamPlayer = %ChanceSound

func _ready() -> void:
	chance_config_window.hide()
	TwitchManager.twitch_chat.message_received.connect(_on_twitch_message)
	player_data = PlayerData.get_saved_data()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_chance_config_window"):
		player_data = PlayerData.get_saved_data()
		message_command_input.text = player_data.chance_command
		message_count_input.text = str(player_data.chance_trigger_threshold)
		message_lifetime_input.text = str(player_data.chance_request_lifetime)
		chance_config_window.show()

func _on_twitch_message(data: TwitchChatMessage) -> void:
	var twitch_id: String = data.chatter_user_id
	var message: String = TwitchManager.get_text_from_message(data, true).strip_edges()
	
	if message.begins_with(player_data.chance_command) \
	and not _has_requested_chance(twitch_id):
		var chance_request_bean: ChanceRequestBean = ChanceRequestBean.new()
		chance_request_bean.twitch_id = twitch_id
		chance_request_bean.timestamp = Time.get_unix_time_from_system()
		chance_requests.append(
			chance_request_bean
		)
	
	_check_chance_triggered()

func _has_requested_chance(twitch_id: String) -> bool:
	chance_requests = chance_requests.filter(
		func (e: ChanceRequestBean):
			var current_time: float = Time.get_unix_time_from_system()
			return e.timestamp >= current_time - player_data.chance_request_lifetime
	)
	
	var found_index: int = chance_requests.find_custom(
		func (e: ChanceRequestBean):
			return e.twitch_id == twitch_id
	)
	
	return found_index >= 0

func _check_chance_triggered() -> void:
	chance_requests = chance_requests.filter(
		func (e: ChanceRequestBean):
			var current_time: float = Time.get_unix_time_from_system()
			return e.timestamp >= current_time - player_data.chance_request_lifetime
	)
	
	if chance_requests.size() >= player_data.chance_trigger_threshold:
		chance_requests.clear()
		chance_request_animation.play("display")
		chance_sound.play()
		await get_tree().create_timer(8.0).timeout
		chance_request_animation.play_backwards("display")

func _on_chance_config_window_close_requested() -> void:
	chance_config_window.hide()

func _on_save_button_pressed() -> void:
	player_data.chance_command = message_command_input.text.strip_edges()
	if player_data.chance_command.length() == 0:
		player_data.chance_command = DEFAULT_CHANCE_COMMAND
	
	if message_count_input.text.is_valid_int():
		player_data.chance_trigger_threshold = int(message_count_input.text)
	
	if message_lifetime_input.text.is_valid_float():
		player_data.chance_request_lifetime = float(message_lifetime_input.text)
	
	PlayerData.save_data(player_data)
	chance_config_window.hide()
