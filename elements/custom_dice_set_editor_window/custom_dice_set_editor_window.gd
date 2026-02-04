extends Window
class_name CustomDiceSetEditorWindow

const DICE_SET_ELEMENT = preload("res://elements/custom_dice_set_editor_window/dice_set_element/dice_set_element.tscn")

signal saved(dice_set: Array[DiceDef])

var dice_set: Array[DiceDef] = []:
	set (new_value):
		dice_set = new_value
		_update_display()

@onready var dice_list: VBoxContainer = %DiceList

func _ready() -> void:
	_update_display()

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	for child in dice_list.get_children():
		child.queue_free()
	
	for element in dice_set:
		var instance: DiceSetElement = DICE_SET_ELEMENT.instantiate()
		instance.dice_def = element
		instance.deleted.connect(
			func ():
				dice_set.erase(element)
				_update_display()
		)
		dice_list.add_child(instance)

func _save_dice_set() -> void:
	saved.emit(dice_set)
	queue_free()

func _on_add_die_button_pressed() -> void:
	var dice_def: DiceDef = DiceDef.new()
	dice_set.append(dice_def)
	_update_display()
