extends Node2D

@export var item: BowWeapon
@export 
var player = null
var index: int = 100
var speed: int = 300
var shooting: bool = false
func _ready():
	player = get_tree().get_first_node_in_group("player")
	set_as_top_level(true)
	set_process(false)

func _on_interactable_area_body_entered(body: Node2D) -> void:
	player = body
	player.collect(item, false)
	index = player.inv.index(item)
	if index == 0:
		set_process(true)
		player.set_damage(item.damage)
		print("item damage : ", item.damage)
		print("The new value of damage is ", player.damage)
	queue_free()
