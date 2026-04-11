extends CanvasLayer

const TOKEN = preload("res://elements/token/token.tscn")
const HUD_DISPLAY_ELEMENT = preload("res://elements/hud_display_element/hud_display_element.tscn")

@onready var dice_roller_control: DiceRollerControl = %DiceRollerControl
@onready var background_image: TextureRect = %BackgroundImage
@onready var token_container: Control = %TokenContainer
@onready var roll_history_animation: AnimationPlayer = %RollHistoryAnimation
@onready var roll_history_list: VBoxContainer = %RollHistoryList
@onready var roll_history_scroll_container: ScrollContainer = $RollHistory/Panel/MarginContainer/VBoxContainer/RollHistoryScrollContainer
@onready var hud_container: HBoxContainer = %HudContainer
@onready var hud_display: Control = %HudDisplay
@onready var note_input: TextEdit = %NoteInput
@onready var player_notes_animation: AnimationPlayer = %PlayerNotesAnimation
@onready var current_twitch_poll: CurrentTwitchPoll = %CurrentTwitchPoll
@onready var dice_result_animation: AnimationPlayer = %DiceResultAnimation
@onready var dice_result_label: Label = %DiceResultLabel
@onready var dice_roll_sound: AudioStreamPlayer = %DiceRollSound
@onready var battle_stances: BattleStance = %BattleStances

@onready var toolbar: Toolbar = %Toolbar
@onready var external_toolbar: Window = %ExternalToolbar

var roll_history_displayed: bool = false
var hud_data: HudData = HudData.new()
var player_data: PlayerData = PlayerData.new()

func _ready() -> void:
	dice_roller_control.hide()
	background_image.hide()
	
	VoiceGeneration.on_image_generated.connect(_on_image_generated)
	ToolsDisplayer.change_background.connect(
		func (image: Texture2D):
			background_image.hide()
			if image:
				_on_image_generated(VoiceGeneration.ImageGenerationType.BACKGROUND, image)
	)
	ToolsDisplayer.add_token.connect(
		func (image: Texture2D):
			if image:
				_on_token_added(image)
	)
	ToolsDisplayer.hud_updated.connect(_update_hud)
	GlobalConfig.config_changed.connect(
		func ():
			print("updated conf !")
			_update_toolbar()
	)
	_update_hud()
	_update_notes()
	_update_toolbar()
	
	GlobalEvents.display_twitch_poll.connect(
		func (displayed: bool):
			current_twitch_poll.visible = displayed
	)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_roll_history"):
		toggle_roll_history()
	
	if event.is_action_pressed("toggle_notes"):
		toggle_notes()
	
	if event.is_action_pressed("toggle_twitch_poll_display"):
		current_twitch_poll.visible = not current_twitch_poll.visible
		GlobalEvents.display_twitch_poll.emit(current_twitch_poll.visible)
	
	if not GlobalConfig.app_state.notes_displayed:
		if event.is_action_pressed("hide_dices"):
			dice_roller_control.hide()
		# Dice shortcuts
		if event.is_action_pressed("dice_shortcut_1"):
			_roll_dice_shortcut(DiceRollShortcut.ShortcutType.NUMBER_1)
		if event.is_action_pressed("dice_shortcut_2"):
			_roll_dice_shortcut(DiceRollShortcut.ShortcutType.NUMBER_2)
		if event.is_action_pressed("dice_shortcut_3"):
			_roll_dice_shortcut(DiceRollShortcut.ShortcutType.NUMBER_3)
		if event.is_action_pressed("dice_shortcut_4"):
			_roll_dice_shortcut(DiceRollShortcut.ShortcutType.NUMBER_4)
		if event.is_action_pressed("dice_shortcut_5"):
			_roll_dice_shortcut(DiceRollShortcut.ShortcutType.NUMBER_5)

func _on_image_generated(type: VoiceGeneration.ImageGenerationType, texture: ImageTexture) -> void:
	if type == VoiceGeneration.ImageGenerationType.BACKGROUND:
		background_image.texture = texture
		background_image.show()

func _on_token_added(token_image: Texture2D) -> void:
	var instance: Token = TOKEN.instantiate()
	instance.image = token_image
	token_container.add_child(instance)
	await get_tree().process_frame
	instance.position = Vector2(1152/2.0, 648/2.0)

func dice_preset_pressed(preset_number: int) -> void:
	if DiceRollShortcut.number_type.has(preset_number):
		_roll_dice_shortcut(DiceRollShortcut.number_type[preset_number])

func _roll_dice_shortcut(shortcut_type: DiceRollShortcut.ShortcutType) -> void:
	var preset_data: Array = DiceSetManager.get_preset(
		int(DiceRollShortcut.type_label[shortcut_type])
	)
	
	if preset_data.size() > 0:
		if dice_result_label.scale.x == 1:
			dice_result_animation.play_backwards("display")
		dice_roller_control.dice_set = preset_data
		dice_roller_control.show()
		dice_roller_control.roll()
		await get_tree().create_timer(0.2).timeout
		dice_roll_sound.play()

func _on_dice_roller_control_roll_finnished(value: int) -> void:
	var roll_label: Label = Label.new()
	roll_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	roll_label.text = "%s" % str(value)
	roll_history_list.add_child(roll_label)
	dice_result_label.text = str(value)
	await get_tree().process_frame
	roll_history_scroll_container.scroll_vertical = int(roll_history_scroll_container.get_v_scroll_bar().max_value)
	dice_result_animation.play("display")
	get_tree().create_timer(5.0).timeout.connect(
		func ():
			if dice_result_label.scale.x == 1:
				dice_result_animation.play_backwards("display")
			,
		CONNECT_ONE_SHOT
	)

func _update_toolbar() -> void:
	if GlobalConfig.data.external_toolbar:
		toolbar.hide()
		external_toolbar.show()
	else:
		external_toolbar.hide()
		toolbar.show()

func _update_hud() -> void:
	hud_display.hide()
	
	hud_data = HudData.get_saved_data()
	
	for child in hud_container.get_children():
		child.queue_free()
	
	if hud_data.data.size() > 0:
		hud_display.show()
		for hud_element in hud_data.data:
			var instance: HudDisplayElement = HUD_DISPLAY_ELEMENT.instantiate()
			instance.hud_element = hud_element
			instance.element_updated.connect(_on_hud_element_updated)
			hud_container.add_child(instance)

func _on_hud_element_updated() -> void:
	HudData.save_data(hud_data)

func _update_notes() -> void:
	player_data = PlayerData.get_saved_data()
	note_input.text = player_data.notes

func _on_note_input_text_changed() -> void:
	player_data.notes = note_input.text
	PlayerData.save_data(player_data)

func toggle_notes() -> void:
	GlobalConfig.app_state.notes_displayed = not GlobalConfig.app_state.notes_displayed
	if GlobalConfig.app_state.notes_displayed:
		player_notes_animation.play("display")
	else:
		note_input.release_focus()
		player_notes_animation.play_backwards("display")

func toggle_roll_history() -> void:
	roll_history_displayed = not roll_history_displayed
	if roll_history_displayed:
		roll_history_animation.play("display")
	else:
		roll_history_animation.play_backwards("display")

func _on_toolbar_combat_mode_toggled() -> void:
	battle_stances.displayed = not battle_stances.displayed
