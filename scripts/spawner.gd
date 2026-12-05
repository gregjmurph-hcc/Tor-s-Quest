extends Area2D


@export var wave: Array[SpawnEntry]

var activated = false

func _on_body_entered(body: Node2D) -> void:
	if activated or not body.is_in_group("player"):
		return
		
	activated = true
	call_deferred("spawn_wave")
	
func spawn_wave():
	var enemies_node = get_node("../../Enemies")
	for entry in wave:
		if entry == null or entry.enemy_scene == null:
			continue
			
		var enemy = entry.enemy_scene.instantiate()
		enemies_node.add_child(enemy)
		enemy.global_position = Vector2((get_viewport_rect().size.x / 2) + entry.offset.x,
										global_position.y + entry.offset.y)
