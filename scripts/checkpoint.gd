extends Area2D

@onready var sprite = $Sprite2D
@onready var label = $Label
@onready var player_start = $"../../../../PlayerStart"
@export var not_active_img: Texture2D
@export var active_img: Texture2D 

var activate = false

func _ready() -> void:
	if not_active_img:
		sprite.texture = not_active_img
	label.hide()

func _on_body_entered(body: Node2D) -> void:
	if activate or not body.is_in_group("player"):
		return
		
	activate = true
	player_start.position = get_global_transform().get_origin()
	if active_img:
		sprite.texture = active_img
	label.show()
	get_tree().create_timer(3.0).timeout.connect(label.hide())
