extends Area2D


@export var speed = 250
@export var lifetime = 3.0

func _ready() -> void:
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	global_position += Vector2.RIGHT * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		body.take_damage(1)
		queue_free()
	elif body.is_in_group("world"):
		queue_free()
