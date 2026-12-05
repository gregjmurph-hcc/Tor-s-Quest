extends CharacterBody2D


signal out_of_lives
signal life_changed(lives: int)
signal health_changed(health: int)
signal gold_changed(gold: int)
signal points_changed(points: int)
signal stage_2_respawn
signal end_stage

@onready var sprite = $AnimatedSprite2D
@onready var coll_shape = $CollisionShape2D
@onready var ptera = $Ptera
@onready var player_start = $"../PlayerStart"
@export var max_health = 3
@export var starting_lives = 3
@export var projectile_scene: PackedScene

const GRAVITY = 2000
const MOVE_SPEED = 200
const SPRINT_SPEED = 250
const JUMP_SPEED = -550
const JUMP_CUT_MULTIPLIER = 0.5
const JUMP_BUFFER_TIME = 0.10
const WALL_JUMP_CONTROL_LOCK = 0.18
const WALL_JUMP_SPEED_X = 300
const WALL_JUMP_SPEED_Y = -450
const WALL_SLIDE_SPEED = 100
const FLY_SPEED = 250
const ACCEL = 2000
const DECEL = 1500
const COYOTE_TIME = 0.05
const WALL_COYOTE_TIME = 0.1
const THROW_COOLDOWN = 0.2
const SCREEN_MARGIN = Vector2(24.0, 24.0)

var jump_buffer_timer = 0.0
var wall_jump_lock_timer = 0.0
var coyote_timer = 0.0
var wall_coyote_timer = 0.0
var throw_timer = 0.0
var last_wall_normal = Vector2.ZERO
var lives: int
var health: int
var gold: int
var points: int
var wall_jump_facing_locked = false
var is_dead = false
var facing = false
var falling = false
var on_ptera = false
var throwing = false
var paused = true

func _ready() -> void:
	hide()
	lives = starting_lives
	health = max_health
	points = 0
	get_off_ptera()

func _physics_process(delta: float) -> void:
	if paused:
		return
		
	if not on_ptera:
		falling = velocity.y > 0.0
		
		var direction = Input.get_axis("left", "right")
		
		if Input.is_action_just_pressed("jump"):
			jump_buffer_timer = JUMP_BUFFER_TIME
		else:
			jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)
		
		wall_jump_lock_timer = maxf(wall_jump_lock_timer - delta, 0.0)
		
		if is_on_floor():
			coyote_timer = COYOTE_TIME
		else:
			coyote_timer = maxf(coyote_timer - delta, 0.0)
			velocity.y += GRAVITY * delta
		
		var touching_wall = is_on_wall() and not is_on_floor()
		if touching_wall:
			last_wall_normal = get_wall_normal()
			wall_coyote_timer = WALL_COYOTE_TIME
		else:
			wall_coyote_timer = maxf(wall_coyote_timer - delta, 0.0)

		var pushing_into_wall = touching_wall and direction != 0.0 and signf(direction) == -signf(last_wall_normal.x)
		var wall_jump_ready = wall_coyote_timer > 0.0 and not is_on_floor()
		var clinging = pushing_into_wall

		if clinging:
			facing = last_wall_normal.x < 0.0
			if velocity.y > WALL_SLIDE_SPEED:
				velocity.y = WALL_SLIDE_SPEED
		
		if is_on_floor() or (touching_wall and wall_jump_lock_timer) or (direction != 0.0 and signf(direction) == signf(last_wall_normal.x)):
			wall_jump_facing_locked = false
				
		if jump_buffer_timer > 0.0 and wall_jump_ready:
			velocity.x = last_wall_normal.x * WALL_JUMP_SPEED_X
			velocity.y = WALL_JUMP_SPEED_Y
			facing = last_wall_normal.x < 0.0
			wall_jump_facing_locked = true
			wall_jump_lock_timer = WALL_JUMP_CONTROL_LOCK
			wall_coyote_timer = 0.0
			jump_buffer_timer = 0.0
		elif jump_buffer_timer > 0.0 and (is_on_floor() or coyote_timer > 0.0):
			velocity.y = JUMP_SPEED
			jump_buffer_timer = 0.0
		
		if not clinging and wall_jump_lock_timer <= 0.0:
			if direction != 0.0:
				velocity.x += direction * ACCEL * delta
				if Input.is_action_pressed("sprint"):
					velocity.x = clampf(velocity.x, -SPRINT_SPEED, SPRINT_SPEED)
				else:
					velocity.x = clampf(velocity.x, -MOVE_SPEED, MOVE_SPEED)
			else:
				velocity.x = move_toward(velocity.x, 0, DECEL * delta)
		
		if not clinging and direction != 0.0 and wall_jump_lock_timer <= 0.0 and not wall_jump_facing_locked:
			facing = direction < 0.0
		
		sprite.flip_h = facing
		
		if Input.is_action_just_released("jump") and velocity.y < 0:
			velocity.y *= JUMP_CUT_MULTIPLIER
		
		move_and_slide()
		update_animation(clinging)
	else:
		ptera_shooter_logic(delta)
		
		move_and_slide()
		update_animation()
		
func ptera_shooter_logic(delta: float):
	var direction = Input.get_axis("up", "down")
	if direction:
		velocity.y += direction * ACCEL * delta
		velocity = velocity.limit_length(FLY_SPEED)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, DECEL * delta)
		
	throw_timer = maxf(throw_timer - delta, 0.0)
	throwing = true if throw_timer > 0 else false
	if not throwing:
		sprite.play("idle")
		
	if Input.is_action_pressed("jump") and throw_timer <= 0:
		var projectile = projectile_scene.instantiate()
		get_tree().current_scene.add_child(projectile)
		projectile.global_position = global_position + Vector2(0, -8)
		
		throw_timer = THROW_COOLDOWN
		sprite.play("throw")
	
func update_animation(clinging: bool = false):
	if not on_ptera:
		sprite.flip_h = facing
		
		if clinging:
			sprite.play("wall_slide")
		elif not is_on_floor():
			if velocity.y < 0:
				sprite.play("jump")
			else:
				sprite.play("fall")
		elif absf(velocity.x) > 10.0:
			sprite.play("walk")
		else:
			sprite.play("idle")

func take_damage(amount: int):
	if is_dead:
		return
		
	health = max(health - amount, 0)
	health_changed.emit(health)
	
	if health == 0:
		lose_life()
		
func heal(amount: int):
	health = min(max_health, amount)
	health_changed.emit(health)
		
func lose_life():
	is_dead = true
	lives -= 1
	life_changed.emit(lives)
	
	if lives < 0:
		out_of_lives.emit()
	else:
		health = max_health
		is_dead = false
		health_changed.emit(health)
		if not on_ptera:
			position = player_start.position
		else:
			stage_2_respawn.emit()
		
func gain_life(amount: int):
	lives += amount
	life_changed.emit(lives)
		
func gain_gold(amount: int):
	gold += amount
	if gold == 100:
		gold = 0
		gain_life(1)
	gold_changed.emit(gold)
	
func gain_points(amount: int):
	points += amount
	points_changed.emit(points)

func reset():
	lives = starting_lives
	health = max_health
	is_dead = false
	gold = 0
	points = 0
	life_changed.emit(lives)
	health_changed.emit(health)
	gold_changed.emit(gold)
	points_changed.emit(points)
	
func get_on_ptera():
	on_ptera = true
	ptera.show()
	coll_shape.shape.radius = 16.0
	coll_shape.shape.height = 38.0
	coll_shape.position.y = -5.0
	sprite.play("idle")
	
func get_off_ptera():
	on_ptera = false
	ptera.hide()
	coll_shape.shape.radius = 6.0
	coll_shape.shape.height = 24.0
	coll_shape.position.y = -12.0
	
func end_of_stage():
	end_stage.emit()
