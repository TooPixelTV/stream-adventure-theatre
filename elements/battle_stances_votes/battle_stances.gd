extends MarginContainer
class_name BattleStance

const CHANCE_TEXT: String = "Tapez %s dans le tchat si vous voulez tenter d'augmenter vos dégats ou réduire les dégâts subits.
Attention cela réduit votre stat chance."

var displayed: bool = false:
	set (new_value):
		displayed = new_value
		if is_inside_tree():
			if displayed:
				var player_data: PlayerData = PlayerData.get_saved_data()
				chance_label.text = CHANCE_TEXT % [player_data.chance_command]
				animation_player.play("display")
			else:
				animation_player.play_backwards("display")

@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var stances_list: VBoxContainer = %StancesList
@onready var chance_label: Label = %ChanceLabel

# Key: TwitchId | Value: "!1", "!2", etc...
var votes: Dictionary[String, String] = {}

var possible_votes: Array[String] = []

func _ready() -> void:
	TwitchManager.twitch_chat.message_received.connect(_on_twitch_message)
	_init_possible_votes()
	_update_votes_display()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_battle_stances_panel"):
		displayed = not displayed

func _init_possible_votes() -> void:
	possible_votes.clear()
	for stance in stances_list.get_children():
		if stance is BattleStanceElement:
			if not possible_votes.has(stance.command):
				possible_votes.append(stance.command)

func _on_twitch_message(message_data: TwitchChatMessage) -> void:
	if not displayed:
		return
	
	var message: String = message_data.message.text.strip_edges().to_lower()
	if not possible_votes.has(message):
		return
	
	var twitch_id: String = message_data.chatter_user_id
	
	votes[twitch_id] = message
	_update_votes_display()

func _update_votes_display() -> void:
	for element in stances_list.get_children():
		if element is BattleStanceElement:
			var vote_count: int = _get_stance_vote(element)
			element.vote_count = vote_count
			element.total_votes = votes.size()

func _get_stance_vote(element: BattleStanceElement) -> int:
	var vote_count: int = 0
	
	for vote_key in votes.keys():
		if votes[vote_key] == element.command:
			vote_count += 1
	
	return vote_count

func _on_panel_container_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			votes.clear()
			await get_tree().process_frame
			_update_votes_display()
