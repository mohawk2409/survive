extends Control
var paused: bool = false

func resume():
	visible = false
	get_tree().paused = false
	paused = false
	$AnimationPlayer.play_backwards("blur")
	
func pause():
	visible = true
	get_tree().paused = true
	paused = true
	$AnimationPlayer.play("blur")

func esc() -> void:
	if Input.is_action_just_pressed("pause"):
		if paused: 
			resume()
		else:
			pause()


func _on_resume_button_pressed() -> void:
	resume()

func _on_save_button_pressed() -> void:
	#save_game()
	var player = get_node_or_null("Player")
	if player:
		Save.contents_to_save.pos_x = player.position.x
		Save.contents_to_save.pos_y = player.position.y
	Save._save()
		# Now, we can call our save function on each node.

func _on_exit_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
	paused = false
func _process(_delta: float) -> void:
	esc()
