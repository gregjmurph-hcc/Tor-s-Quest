extends Area2D


enum collectible_kind { GOLD, ONE_UP }

@onready var sprite = $Sprite2D
@export var kind: collectible_kind
@export var gold_img: Texture2D
@export var one_up_img: Texture2D

func _ready() -> void:
	if kind == collectible_kind.GOLD:
		sprite.texture = gold_img
	else:
		sprite.texture = one_up_img

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
		
	if kind == collectible_kind.GOLD:
		body.gain_gold(1)
	else:
		body.gain_life(1)
	queue_free()
