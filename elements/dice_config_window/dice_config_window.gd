extends Window
class_name DiceConfigWindow

@onready var shorcut_list: VBoxContainer = %ShorcutList

func _ready() -> void:
	show()

func _on_close_requested() -> void:
	queue_free()

func _update_presets() -> void:
	for child in shorcut_list.get_children():
		if child is DiceShortcutListElement:
			child.update_display()
