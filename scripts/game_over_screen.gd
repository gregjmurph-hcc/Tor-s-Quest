extends CanvasLayer


signal restart_game

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_restart_button_pressed() -> void:
	restart_game.emit()

func _on_exit_button_pressed() -> void:
	get_tree().quit()
