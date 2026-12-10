extends Node2D

const LIFE_POTION = preload("uid://dw0r06xno11gv")
@export var item: InvItem
var player = null

func _ready():
	player = get_tree().get_first_node_in_group("player")

func _on_interactable_area_body_entered(body: Node2D) -> void:
	if player.has_method("collect"):
		print("i'm taking the stick")
		player.collect(item, false)
		GameState.mark_removed(self)
		queue_free()
# Make a special thing for the arrows
