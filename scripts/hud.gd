extends CanvasLayer


@onready var player = $"../Player"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_lives_label(player.lives)
	hide()
	
func update_lives_label(lives: int):
	if lives < 0:
		return
	$LivesLabel.text = "x " + str(lives)
	
func update_score_label(points: int):
	$ScoreLabel.text = str(points)

func update_gold_label(gold: int):
	$GoldLabel.text = "x " + str(gold)
	
func _on_player_life_changed(lives: int) -> void:
	update_lives_label(lives)
	
func _on_player_gold_changed(gold: int) -> void:
	update_gold_label(gold)

func _on_player_points_changed(points: int) -> void:
	update_score_label(points)
