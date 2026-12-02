extends Node

@export var stage_scenes: Array[PackedScene]
@export var stage_backgrounds: Array[PackedScene]
@export var stage_start_positions: Array[Vector2]
@onready var stage_container = $StageContainer
@onready var player = $Player
@onready var player_start = $PlayerStart
@onready var player_follow_camera = $Player/FollowCamera2D
@onready var fixed_camera = $FixedCamera2D
@onready var hud = $Hud
@onready var pause_screen = $PauseScreen
@onready var game_over_screen = $GameOverScreen

var current_stage: Node2D
var current_stage_num = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stage_container.hide()
	create_stage()
	
func create_stage():
	var index = current_stage_num - 1
	clear_stage()
	if index < stage_backgrounds.size() and stage_backgrounds[index] != null:
		stage_container.add_child(stage_backgrounds[index].instantiate())
		
	current_stage = stage_scenes[index].instantiate() as Node2D
	stage_container.add_child(current_stage)
	
	if index < stage_start_positions.size():
		player_start.position = stage_start_positions[index]
	setup_stage(index)
	player.position = player_start.position
	
func setup_stage(index):
	if index == 0:
		player.get_off_ptera()
	elif index == 1:
		player.get_on_ptera()
		player_follow_camera.enabled = false
		fixed_camera.enabled = true
	elif index == 2:
		player.get_off_ptera()
		player_follow_camera.enabled = false
		fixed_camera.enabled = true
	
func clear_stage():
	for child in stage_container.get_children():
		child.queue_free()
	current_stage = null
	
func advance_stage():
	current_stage_num += 1
	create_stage()
		
func _on_title_screen_start_game() -> void:
	$Stage1Background.hide()
	stage_container.show()
	player.paused = false
	player.show()
	hud.show()

func _on_pause_screen_restart_game() -> void:
	current_stage.queue_free()
	player.gold = 0
	player.gain_gold(0)
	player.position = player_start.position
	create_stage()

func _on_game_over_screen_restart_game() -> void:
	current_stage_num = 1
	current_stage.queue_free()
	player.paused = false
	player.reset()
	player_start.position = Vector2(64, 448)
	player.position = player_start.position
	pause_screen.game_started = true
	game_over_screen.hide()
	create_stage()

func _on_player_out_of_lives() -> void:
	player.paused = true
	pause_screen.game_started = false
	game_over_screen.show()

func _on_goal_next_stage() -> void:
	player.paused = true
	player.heal(3)
	advance_stage()
	create_stage()
	player.paused = false
