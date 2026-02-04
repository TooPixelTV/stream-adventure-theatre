extends Window
class_name InputRemapWindow

func _on_close_requested() -> void:
	queue_free()
