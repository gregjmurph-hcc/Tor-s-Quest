extends Area2D


@onready var label = $Label
@onready var player_start = $"../../../../PlayerStart"

var activate = false

func _ready() -> void:
	label.hide()

func _on_body_entered(body: Node2D) -> void:
	if activate or not body.is_in_group("player"):
		return
		
	activate = true
	player_start.position = get_global_transform().get_origin()
	label.show()
