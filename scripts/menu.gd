extends Control

var player = null

func _ready():
	player = get_tree().get_first_node_in_group("player")
func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	print("game started")
func _on_options_button_pressed() -> void:
	pass # Replace with function body.

func _on_exit_button_pressed() -> void:
	get_tree().quit()
	print("exited")


func _on_continue_button_pressed() -> void:
	# Note: This can be called from anywhere inside the tree. This function
	# is path independent.
	Save._load()
	player = get_node_or_null("Player")
	if player:
		player.position.x = Save.contents_to_save.pos_x
		player.position.y = Save.contents_to_save.pos_y
	else:
		print("contents_to_save.pos_x : ",Save.contents_to_save.pos_x)
		print("contents_to_save.pos_y : ",Save.contents_to_save.pos_y)
