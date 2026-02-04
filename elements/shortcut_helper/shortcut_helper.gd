extends CanvasLayer
class_name ShortcurHelper

const SHORTCUT_ELEMENT = preload("res://elements/shortcut_helper/shortcut_element.tscn")

const DISPLAY_ANIM_DURATION: float = 0.2

@export var shortcuts: Array[ShortcutBean] = []:
	set (new_value):
		shortcuts = new_value
		_update_display()

@onready var shortcuts_list: HFlowContainer = %ShortcutsList
@onready var panel_container: PanelContainer = %PanelContainer

var display_tween: Tween

func _ready() -> void:
	_update_display()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("display_shortcuts"):
		_display_helper(true)
	elif event.is_action_released("display_shortcuts"):
		_display_helper(false)

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	for child in shortcuts_list.get_children():
		child.queue_free()
	
	for shortcut in shortcuts:
		var instance: ShortcutElement = SHORTCUT_ELEMENT.instantiate()
		instance.shortcut = shortcut
		shortcuts_list.add_child(instance)

func _display_helper(displayed: bool) -> void:
	if display_tween != null:
		display_tween.kill()
		display_tween = null
	display_tween = create_tween()
	
	if displayed:
		display_tween.tween_property(panel_container, "position:y", -panel_container.size.y, DISPLAY_ANIM_DURATION)
	else:
		display_tween.tween_property(panel_container, "position:y", 0.0, DISPLAY_ANIM_DURATION)
