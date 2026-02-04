extends PanelContainer
class_name ImageGridElement

signal element_selected(element: Texture2D)

@export var image_texture: Texture2D:
	set (new_value):
		image_texture = new_value
		_update_display()

@export var selected: bool = false:
	set (new_value):
		selected = new_value
		_update_display()

@onready var image: TextureRect = %Image

func _ready() -> void:
	_update_display()

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			selected = not selected
			if selected:
				element_selected.emit(self)
			else:
				element_selected.emit(null)

func _update_display() -> void:
	if not is_inside_tree():
		return
	
	if image_texture:
		image.texture = image_texture
	
	if selected:
		set_border(5)
	else:
		set_border(0)

func set_border(width: int, color: Color = Color.DARK_RED):
	var style := StyleBoxFlat.new()
	style.border_width_left = width
	style.border_width_right = width
	style.border_width_top = width
	style.border_width_bottom = width
	style.border_color = color

	add_theme_stylebox_override("panel", style)
