extends HBoxContainer
class_name ShortcutElement

@export var shortcut: ShortcutBean = ShortcutBean.new():
	set (new_value):
		shortcut = new_value
		_update_display()

@onready var shortcut_name: Label = %ShortcutName
@onready var shortcut_key: Label = %ShortcutKey

func _ready() -> void:
	_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	shortcut_name.text = shortcut.shortcut_name
	shortcut_key.text = shortcut.shortcut
