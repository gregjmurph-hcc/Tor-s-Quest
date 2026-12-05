extends Node2D


@onready var layers = $Layers
@onready var spawners = $Spawners
@onready var checkpoints = $Checkpoints
@onready var enemies = $Enemies
@onready var diplos = $Diplos
@onready var goal = $Goal
@onready var player = $"../../Player"
@onready var player_start = $"../../PlayerStart"
@export var speed = 100

var reset_groups: Array[Node2D]
var start_positions: Array[Vector2]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reset_groups = [layers, spawners, checkpoints, enemies, goal]
	
	for group in reset_groups:
		start_positions.append(group.global_position)
	
	player.stage_2_respawn.connect(_on_player_stage_2_respawn)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for group in reset_groups:
		if not is_instance_valid(group):
			continue
		group.global_position += Vector2.LEFT * speed * delta

func respawn_player():
	for enemy in enemies.get_children():
		enemy.queue_free()
		
	for i in range(reset_groups.size()):
		reset_groups[i].global_position = start_positions[i]
	
	for spawner in spawners.get_children():
		spawner.activated = false
		
	for diplo in diplos.get_children():
		diplo.reset()
		
	player.global_position = player_start.global_position
		
func _on_player_stage_2_respawn():
	respawn_player()
