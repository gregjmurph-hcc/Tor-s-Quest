extends CharacterBody2D


enum State { PATROL, CHARGE, DASH, RECOVER }

@onready var contact_area = $ContactArea
@onready var detection_area = $DetectionArea
@onready var wall_ray = $WallRay
@onready var ledge_ray = $LedgeRay
@onready var sprite = $AnimatedSprite2D
@export var detection_forward_offset = 60.0
@export var wall_ray_length = 20.0
@export var wall_probe_forward = 12.0
@export var ledge_probe_forward = 12.0
@export var move_speed = 50
@export var patrol_distance = 100
@export var can_dash = false
@export var dash_speed = 220
@export var charge_duration = 0.6
@export var dash_duration = 0.35
@export var recovery_duration = 0.8
@export var points = 100

const GRAVITY = 2000

var state = State.PATROL
var state_timer = 0.0
var direction = -1.0
var start_x: float
var player: Node2D
var facing = false

func _ready() -> void:
	start_x = global_position.x

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		
	match state:
		State.PATROL:
			update_patrol_direction()
			patrol()
			if can_dash:
				check_for_player()
		State.CHARGE:
			velocity.x = 0.0
			state_timer -= delta
			if state_timer <= 0.0:
				state = State.DASH
				state_timer = dash_duration
		State.DASH:
			velocity.x = direction * dash_speed
			sprite.speed_scale = 1.5
			state_timer -= delta
			if state_timer <= 0.0:
				state = State.RECOVER
				state_timer = recovery_duration
		State.RECOVER:
			velocity.x = 0.0
			sprite.speed_scale = 1.0
			state_timer -= delta
			if state_timer <= 0.0:
				state = State.PATROL
			
	if direction != 0.0:
		facing = direction < 0.0
	
	sprite.flip_h = facing
	update_detection_direction()

	move_and_slide()
	
func update_probes():
	var dir = signf(direction)
	if dir == 0.0:
		dir = 1.0
		
	wall_ray.position.y = dir * wall_probe_forward
	ledge_ray.position.x = dir * ledge_probe_forward
	
	wall_ray.target_position = Vector2(0.0, dir * wall_ray_length)
	
	wall_ray.force_raycast_update()
	wall_ray.force_raycast_update()
	
func update_patrol_direction():
	update_probes()
	
	if wall_ahead() or ledge_missing():
		direction *= -1.0
		update_probes()
	else:
		check_patrol_bounds()
	
func wall_ahead():
	return wall_ray.is_colliding()
	
func ledge_missing():
	if not is_on_floor():
		return false
	return not ledge_ray.is_colliding()
	
func check_patrol_bounds():
	if global_position.x < start_x - patrol_distance:
		direction = 1.0
	elif global_position.x > start_x + patrol_distance:
		direction = -1.0
	
func update_detection_direction():
	detection_area.position.x = absf(detection_forward_offset) * direction

func patrol():
	velocity.x = direction * move_speed
	
func check_for_player():
	if not is_instance_valid(player):
		return
		
	var dx = player.global_position.x - global_position.x
	var new_direction = signf(dx)
	if new_direction == 0.0:
		return
	direction = new_direction
	state = State.CHARGE
	state_timer = charge_duration

func _on_contact_area_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
		
	var top = global_position.y - $CollisionShape2D.shape.size.y / 2
		
	if body.falling and body.global_position.y < top:
		body.velocity.y = -500.0
		body.gain_points(points)
		queue_free()
	else:
		body.take_damage(1)
		
func _on_player_spotted(body: Node2D):
	if body.is_in_group("player"):
		player = body
		
func _on_player_lost(body: Node2D):
	if body == player:
		player = null
