extends Control


func _on_try_again_button_pressed() -> void:
	get_tree().change_scene_to_file('res://scenes/game.tscn') 
	# --> I have to make a difference with the GameState


func _on_exit_button_pressed() -> void:
	get_tree().quit()
