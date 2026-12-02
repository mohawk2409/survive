extends Area2D

var player = null

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

@onready var timer = $Timer
func _on_body_entered(body: Node2D) -> void:
	#body.get_node("CollisionShape2D").queue_free()
	if body == player:
		timer.start()
	
func _on_timer_timeout() -> void:
	print(get_tree())
	if player.health == 0 or player.position.y > 150:
		get_tree().reload_current_scene()
