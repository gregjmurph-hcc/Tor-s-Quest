extends CharacterBody2D


enum Behavior { BITE, SHOOTER }

@onready var sprite = $AnimatedSprite2D
@onready var detection_area = $DetectionArea
@export var behavior = Behavior.BITE
@export var projectile_scene: PackedScene
@export var detection_forward_offset = 0.0
@export var attack_cooldown = 1.0
@export var facing = false

var player: Node2D
var attack_timer = 0.0
var direction = Vector2.RIGHT
var shooting = false
var projectile_fired = false

func _ready() -> void:
	sprite.flip_h = facing
	direction = Vector2.LEFT if facing else Vector2.RIGHT
	detection_area.position.x = absf(detection_forward_offset) * direction.x
	sprite.frame_changed.connect(_on_sprite_frame_changed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	
	if not is_instance_valid(player) or attack_timer > 0.0 or shooting:
		return
	if behavior == Behavior.BITE:
		bite()
	else:
		shooting = true
		projectile_fired = false
		sprite.play("shoot")
	
func bite():
	sprite.play("bite")
	player.take_damage(1)
	attack_timer = attack_cooldown
	
func shoot():
	if projectile_scene == null:
		return
		
	var projectile = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position + Vector2(0, -23)
	projectile.set_direction(direction)

func _on_player_spotted(body: Node2D):
	if body.is_in_group("player"):
		player = body
		
func _on_player_lost(body: Node2D):
	if body == player:
		player = null

func _on_sprite_frame_changed() -> void:
	if sprite.animation == "shoot" and sprite.frame == 2 and not projectile_fired:
		projectile_fired = true
		shoot()

func _on_sprite_animation_finished() -> void:
	if sprite.animation == "shoot":
		shooting = false
		attack_timer = attack_cooldown
