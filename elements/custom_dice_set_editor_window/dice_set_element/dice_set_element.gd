extends HBoxContainer
class_name DiceSetElement

signal deleted

@export var dice_def: DiceDef = DiceDef.new():
	set (new_value):
		dice_def = new_value
		_update_value()

@onready var dice_select: OptionButton = %DiceSelect
@onready var color_picker_button: ColorPickerButton = %ColorPickerButton

func _ready() -> void:
	_update_value()

func _update_value() -> void:
	if not is_inside_tree():
		return
	
	dice_select.selected = 0
	for index in dice_select.item_count:
		if dice_select.get_item_text(index) == dice_def.shape.name:
			dice_select.selected = index
			break
	
	color_picker_button.color = dice_def.color

func _on_delete_button_pressed() -> void:
	deleted.emit()

func _on_color_picker_button_color_changed(color: Color) -> void:
	dice_def.color = color

func _on_dice_select_item_selected(index: int) -> void:
	dice_def.shape = DiceShape.new(dice_select.get_item_text(index))
