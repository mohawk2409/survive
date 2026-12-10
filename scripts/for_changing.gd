extends Area2D

var entered: bool
func _ready():
	entered = false
func _on_body_entered(body: Node2D) -> void:
	entered = true

func _on_body_exited(body: Node2D) -> void:
	entered = false

func _process(delta):
	if entered:
		if Input.is_action_just_pressed("fly"):
			print("hey")
			get_tree().change_scene_to_file("res://scenes/room_1_house_1.tscn")
