extends Node2D
## Inside of the abandoned house (used in room_1_house_1.tscn).
## The door on the left takes the player back outside with GameState.go_to().

## Scene to go back to, and the Marker2D (path inside that scene) where the player appears.
@export_file("*.tscn") var exit_scene := "res://scenes/game.tscn"
@export var exit_spawn := NodePath("for_changing/Spawn")

var player_at_exit := false

@onready var exit_hint: Label = $Exit/Hint


func _ready() -> void:
	exit_hint.visible = false


func _process(_delta: float) -> void:
	if player_at_exit and Input.is_action_just_pressed("fly"):
		GameState.go_to(exit_scene, exit_spawn)


func _on_exit_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_at_exit = true
		exit_hint.visible = true


func _on_exit_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_at_exit = false
		exit_hint.visible = false
