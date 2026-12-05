extends Node

@export var stage_scenes: Array[PackedScene]
@export var stage_start_positions: Array[Vector2]
@onready var stage_container = $StageContainer
@onready var player = $Player
@onready var player_start = $PlayerStart
@onready var player_camera = $Player/FollowCamera2D
@onready var fixed_camera = $FixedCamera2D
@onready var hud = $Hud
@onready var pause_screen = $PauseScreen
@onready var game_over_screen = $GameOverScreen

var current_stage: Node2D
var current_stage_num = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stage_container.hide()
	player_camera.enabled = false
	fixed_camera.enabled = true
	
func create_stage():
	var index = current_stage_num - 1
	clear_stage()
	current_stage = stage_scenes[index].instantiate() as Node2D
	stage_container.add_child(current_stage)
	
	if index < stage_start_positions.size():
		player_start.position = stage_start_positions[index]
	setup_stage(index)
	player.global_position = player_start.position
	
func setup_stage(index):
	if index == 0:
		player.get_off_ptera()
		player_camera.enabled = true
		fixed_camera.enabled = false
	elif index == 1:
		player.get_on_ptera()
		player_camera.enabled = false
		fixed_camera.enabled = true
	
func clear_stage():
	for child in stage_container.get_children():
		child.queue_free()
	current_stage = null
	
func advance_stage():
	current_stage_num += 1
	if current_stage_num == 3:
		player.paused = true
		player.hide()
		pause_screen.game_started = false
		clear_stage()
		hud.hide()
		game_over_screen.show_score(player.points)
		game_over_screen.win_back()
		game_over_screen.show()
	else:
		create_stage()
		
func _on_title_screen_start_game() -> void:
	$Stage1Background.hide()
	stage_container.show()
	player.paused = false
	player.show()
	hud.show()
	create_stage()

func _on_pause_screen_restart_game() -> void:
	current_stage.queue_free()
	player.gold = 0
	player.gain_gold(0)
	player.position = player_start.position
	create_stage()

func _on_game_over_screen_restart_game() -> void:
	current_stage_num = 1
	if current_stage:
		current_stage.queue_free()
	player.paused = false
	player.reset()
	player_start.position = stage_start_positions[0]
	player.position = player_start.position
	pause_screen.game_started = true
	game_over_screen.hide()
	hud.show()
	create_stage()
	player.show()

func _on_player_out_of_lives() -> void:
	player.paused = true
	pause_screen.game_started = false
	game_over_screen.show()

func _on_player_end_stage() -> void:
	player.paused = true
	player.heal(3)
	advance_stage()
	player.paused = false
