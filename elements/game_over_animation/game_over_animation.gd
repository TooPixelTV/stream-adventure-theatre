extends CanvasLayer
class_name GameOverAnimation

var is_displayed: bool = false

@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var game_over_sound: AudioStreamPlayer = %GameOverSound

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("display_game_over") and not is_displayed:
		is_displayed = true
		game_over_sound.play()
		animation_player.play("display")
	
	if event.is_action_pressed("ui_accept") and is_displayed:
		is_displayed = false
		animation_player.play_backwards("display")
