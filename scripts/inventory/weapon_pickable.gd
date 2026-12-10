extends Node2D

@export var item: Weapon
var player = null
var index: int = 100

func _ready():
	player = get_tree().get_first_node_in_group("player")

func _on_interactable_area_body_entered(body: Node2D) -> void:
	player = body
	player.collect(item, true)
	index = player.inv.index(item)
	print("The axe index is ", index)
	if index == 0:
		#player.set_damage(item.damage)
		player.setww(true)
		print("item damage : ", item.damage)
		
		print("The new value of damage is ", player.damage)
	GameState.mark_removed(self)

	queue_free()
	
func attack(player: CharacterBody2D) -> void:
	print("I attack ", name)
