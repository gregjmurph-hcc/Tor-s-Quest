extends CharacterBody2D


@onready var player = $"../../../../Player"
@export var target_height = 0.0
@export var speed = 600
@export var retreat_speed = 900
@export var health = 10
@export var points = 0

var start_position = Vector2.ZERO
var alerted = false
var retreating = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_position = global_position
	alerted = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not alerted:
		return

	if position.y > target_height and not retreating:
		position += Vector2.UP * speed * delta
		
	if position.y < start_position.y and retreating:
		position += Vector2.DOWN * speed * delta

func _on_contact_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)

func _on_trigger_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		alerted = true
		
func take_damage(amount: int):
	health -= amount
	if health <= 0:
		player.gain_points(points)
		retreating = true
		
func reset():
	global_position = start_position
	health = 20
	alerted = false
	retreating = false
