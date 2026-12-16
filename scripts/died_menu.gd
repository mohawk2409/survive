extends Control

@export var exit_spawn := NodePath("Spawn")
func _on_try_again_button_pressed() -> void:
	#get_tree().call_deferred("change_scene_to_file", "res://scenes/game.tscn")
	GameState.go_to("res://scenes/game.tscn", exit_spawn) 
	# --> I have to make a difference with the GameState


func _on_exit_button_pressed() -> void:
	get_tree().quit()
