extends HBoxContainer
class_name DiceShortcutListElement

const CUSTOM_DICE_SET_EDITOR_WINDOW = preload("res://elements/custom_dice_set_editor_window/custom_dice_set_editor_window.tscn")

@export var type: DiceRollShortcut.ShortcutType = DiceRollShortcut.ShortcutType.NUMBER_1:
	set (new_value):
		type = new_value

@onready var shortcut_label: Label = %ShortcutLabel

func _ready() -> void:
	shortcut_label.text = DiceRollShortcut.type_label[type]

func _on_edit_button_pressed() -> void:
	for child in get_children():
		if child is CustomDiceSetEditorWindow:
			child.popup_centered()
			child.grab_focus()
			return
	
	var instance: CustomDiceSetEditorWindow = CUSTOM_DICE_SET_EDITOR_WINDOW.instantiate()
	instance.dice_set = DiceSetManager.get_preset(int(DiceRollShortcut.type_label[type]))
	instance.saved.connect(
		func (dice_set: Array[DiceDef]):
			DiceSetManager.save_preset(DiceRollShortcut.type_label[type], dice_set)
	)
	add_child(instance)
