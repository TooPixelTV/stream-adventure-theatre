extends Control
class_name Token

const HUD_DISPLAY_ELEMENT = preload("res://elements/hud_display_element/hud_display_element.tscn")

const ZOOM_SPEED: float = 0.01
const MIN_SCALE: float= 0.01
const MAX_SCALE: float= 10.0

const MIN_TALK_AUDIO: float = -80.0
const MAX_TALK_AUDIO: float = -30.0
const MAX_TOKEN_Y: float = 1.5
const MAX_TOKEN_X: float = 1.2

@export var image: Texture2D = null:
	set (new_value):
		image = new_value
		_update_display()

@onready var token_image: TextureRect = %TokenImage
@onready var token_hud_container: HBoxContainer = %TokenHudContainer
@onready var hud_pivot: Control = %HudPivot
@onready var token_image_pivot: Control = %TokenImagePivot

var is_dragging := false
var is_dragging_hud := false
var drag_offset := Vector2.ZERO
var hud_drag_offset := Vector2.ZERO
var token_hud_displayed: bool = false:
	set (new_value):
		token_hud_displayed = new_value
		if is_inside_tree():
			hud_pivot.visible = token_hud_displayed
var hud_data: HudData = HudData.new()

var talk_tween: Tween = null

func _ready() -> void:
	hud_pivot.visible = false
	_update_display()
	_update_token_hud()
	GlobalEvents.token_hud_updated.connect(_update_token_hud)

#func _process(_delta: float) -> void:
	#if token_hud_displayed:
		#var hud_position: Vector2 = Vector2(0, 0)
		#hud_position = token_image.position + token_image.get_rect().size / 2
		#hud_pivot.position.x = hud_position.x

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("remove_current_token") and is_dragging:
		queue_free()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	if image:
		token_image.texture = image
		await get_tree().process_frame
		token_image.pivot_offset = token_image.size / 2

func _update_token_hud() -> void:
	var old_hud_elements: Array[HudElement] = []
	for child in token_hud_container.get_children():
		if child is HudDisplayElement:
			old_hud_elements.append(child.hud_element)
		child.queue_free()
	
	hud_data = HudData.get_saved_data(true)
	
	if hud_data.data.size() > 0:
		for hud_element in hud_data.data:
			var instance: HudDisplayElement = HUD_DISPLAY_ELEMENT.instantiate()
			instance.hud_element = hud_element
			
			var found_index: int = old_hud_elements.find_custom(
				func (e: HudElement):
					return e.label == hud_element.label
			)
			if found_index >= 0:
				instance.hud_element.current_value = old_hud_elements[found_index].current_value
			
			token_hud_container.add_child(instance)

func _on_token_image_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if ToolsDisplayer.mic_dialog_enabled:
				if event.pressed:
					ToolsDisplayer.set_mic_dialog_token(self)
			elif ToolsDisplayer.token_delete_enabled:
				if event.pressed:
					ToolsDisplayer.token_delete_enabled = false
					queue_free()
			else:
				is_dragging = true
				drag_offset = get_viewport().get_mouse_position() - global_position
		else:
			is_dragging = false
	
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			token_hud_displayed = not token_hud_displayed
	
	# ZOOM (roulette)
	elif event is InputEventMouseButton and event.button_index in [
		MOUSE_BUTTON_WHEEL_UP,
		MOUSE_BUTTON_WHEEL_DOWN
	]:
		var direction := 1.0
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			direction = -1.0

		if event.alt_pressed:
			token_image.rotation += direction * deg_to_rad(5.0)
			return

		var factor := 1.0 + (ZOOM_SPEED * direction)
		var new_scale := token_image.scale * factor
		new_scale.x = clamp(new_scale.x, MIN_SCALE, MAX_SCALE)
		new_scale.y = new_scale.x

		token_image.scale = new_scale
	elif event is InputEventMouseMotion:
		if is_dragging:
			global_position = get_viewport().get_mouse_position() - drag_offset

func _on_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if token_hud_displayed:
			if event.pressed:
				is_dragging_hud = true
				hud_drag_offset = get_viewport().get_mouse_position() - hud_pivot.global_position
			else:
				is_dragging_hud = false
	elif event is InputEventMouseMotion:
		if is_dragging_hud:
			hud_pivot.global_position = get_viewport().get_mouse_position() - hud_drag_offset

func token_talk_animation(audio_volume: float) -> void:
	if talk_tween != null:
		talk_tween.kill()
		talk_tween = null
	
	talk_tween = create_tween()
	var x_scale: float = 1.0
	var y_scale: float = 1.0
	
	if audio_volume > MIN_TALK_AUDIO:
		audio_volume = clamp(audio_volume, MIN_TALK_AUDIO, MAX_TALK_AUDIO)
		var t = inverse_lerp(MIN_TALK_AUDIO, MAX_TALK_AUDIO, audio_volume)
		x_scale = lerp(1.0, MAX_TOKEN_X, t)
		y_scale = lerp(1.0, MAX_TOKEN_Y, t)
		x_scale = lerp(MAX_TOKEN_X, 1.0, t)
	talk_tween.tween_property(token_image_pivot, "scale", Vector2(x_scale, y_scale), MicAnalyser.ANALYSER_INTERVAL)
	
	
