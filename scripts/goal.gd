extends Area2D


signal next_stage

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		next_stage.emit()

	queue_free()
