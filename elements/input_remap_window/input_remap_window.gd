extends Window
class_name InputRemapWindow

func _ready() -> void:
	show()

func _on_close_requested() -> void:
	GlobalEvents.input_map_updated.emit()
	queue_free()
