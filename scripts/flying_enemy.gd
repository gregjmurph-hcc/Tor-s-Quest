extends CharacterBody2D


enum Behavior { NORMAL, SHOOTER, ZIGZAG }

@onready var player = $"../../../../Player"
@export var behavior = Behavior.NORMAL
@export var projectile_scene: PackedScene
@export var health = 2
@export var points = 100
@export var approach_speed = 180
@export var slow_speed = 45
@export var stop_x = 800.0
@export var fire_rate = 1.5
@export var zigzag_speed = 250
@export var zigzag_width = 200
@export var zigzag_amount = 5

var elaped = 0.0
var fire_timer = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	elaped += delta
	
	match behavior:
		Behavior.NORMAL:
			global_position.x -= slow_speed * delta
		Behavior.SHOOTER:
			move_and_shoot(delta)
		Behavior.ZIGZAG:
			move_zigzag(delta)
	
	if global_position.x < -320.0:
		queue_free()
		
func move_and_shoot(delta: float):
	if global_position.x > stop_x:
		global_position.x -= approach_speed * delta
	else:
		global_position.x -= slow_speed * delta
		fire_timer -= delta
		if fire_timer <= 0.0:
			shoot()
			fire_timer = fire_rate
			
func move_zigzag(delta: float):
	var forward = Vector2.LEFT
	var side = Vector2(-forward.y, forward.x)
	var wiggle = cos(elaped * zigzag_amount) * zigzag_width
	global_position += (forward * zigzag_speed + side * wiggle) * delta
		
func shoot():
	if projectile_scene == null:
		return
		
	var projectile = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position
	projectile.direction = Vector2.LEFT
	
func _on_contact_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)
		
func take_damage(amount: int):
	health -= amount
	if health <= 0:
		player.gain_points(points)
		queue_free()
