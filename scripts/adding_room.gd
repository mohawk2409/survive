extends Node2D

func _ready():
	visible = false

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		visible = true
