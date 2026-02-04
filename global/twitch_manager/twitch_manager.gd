extends Node

signal twitch_status_updated

@onready var twitch_service: TwitchService = %TwitchService
@onready var twitch_chat: TwitchChat = %TwitchChat
@onready var twitch_eventsub: TwitchEventsub = %TwitchEventsub

# EventListeners
@onready var poll_begin_listener: TwitchEventListener = %PollBeginListener
@onready var poll_end_listener: TwitchEventListener = %PollEndListener
@onready var poll_progress_listener: TwitchEventListener = %PollProgressListener

var current_user: TwitchUser

func _ready() -> void:
	twitch_service.auth.token._load_tokens()
	
	var setup_success: bool = await twitch_service.setup()
	
	if setup_success:
		print("Twitch Service successfully set up and authenticated!")
		# Now you can proceed with other Twitch interactions
		await get_self_info()
	else:
		printerr("Twitch Service setup failed. Check authentication.")
	
	twitch_status_updated.emit()

func get_self_info():
	current_user = await twitch_service.get_current_user()
	if current_user:
		print("Authenticated as: %s (ID: %s)" % [current_user.display_name, current_user.id])
		twitch_chat.broadcaster_user = current_user
		twitch_chat.sender_user = current_user
		twitch_chat.subscribe()
		
		# EventSub subscriptions
		twitch_service.subscribe_event(
			TwitchEventsubDefinition.CHANNEL_POLL_BEGIN,
			{
				&"broadcaster_user_id": current_user.id
			}
		)
		twitch_service.subscribe_event(
			TwitchEventsubDefinition.CHANNEL_POLL_END,
			{
				&"broadcaster_user_id": current_user.id
			}
		)
		twitch_service.subscribe_event(
			TwitchEventsubDefinition.CHANNEL_POLL_PROGRESS,
			{
				&"broadcaster_user_id": current_user.id
			}
		)
	else:
		printerr("Could not get current user info.")

func get_text_from_message(message_data: TwitchChatMessage, to_lower: bool = true) -> String:
	var text: String = ""
	
	if message_data and message_data.message and message_data.message.text:
		text = message_data.message.text
	
	if to_lower:
		text = text.to_lower()
	
	return text
