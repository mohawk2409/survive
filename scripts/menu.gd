extends Control

var player = null

func _ready():
	player = get_tree().get_first_node_in_group("player")
	$VBoxContainer/continue_button.disabled = not GameState.has_save()
func _on_start_button_pressed() -> void:
	GameState.new_game()
	
func _on_options_button_pressed() -> void:
	pass # Replace with function body.

func _on_exit_button_pressed() -> void:
	get_tree().quit()
	print("exited")


func _on_continue_button_pressed() -> void:
	GameState.load_game()
