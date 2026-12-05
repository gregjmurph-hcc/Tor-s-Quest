extends CanvasLayer


signal restart_game

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func _on_restart_button_pressed() -> void:
	restart_game.emit()

func _on_exit_button_pressed() -> void:
	get_tree().quit()

func show_score(points: int):
	$Score.show()
	$Score.text = str(points)
	
func win_back():
	$ColorRect.hide()
	$LevelOneBgWhole.show()
