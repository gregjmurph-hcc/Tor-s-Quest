extends Area2D


@onready var sprite = $Sprite2D
@export var speed = 250
@export var lifetime = 3.0

var direction = Vector2.RIGHT

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func set_direction(new_direction: Vector2):
	direction = new_direction.normalized()
	if direction.x == 1.0:
		sprite.flip_h = false
	elif direction.x == -1.0:
		sprite.flip_h = true
	
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)
		queue_free()
	elif body.is_in_group("world"):
		queue_free()
