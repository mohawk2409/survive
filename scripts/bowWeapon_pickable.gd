extends Area2D
"""
@export var item: BowWeapon
@export 
var player = null
var index: int = 100
var speed: int = 300
var shooting: bool = false
func _ready():
	player = get_tree().get_first_node_in_group("player")
	set_as_top_level(true)
	set_process(false)"""

@export var speed: float = 300.0
@export var max_distance: float = 300.0
@onready var arrow: Sprite2D = $arrow

var direction: int = 1   # 1 = right, -1 = left
var damage: int = 1
var travelled: float = 0.0
var player = null
func _ready() -> void:
	arrow.flip_h = direction < 0          # point the arrow the right way
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	var step := speed * delta                 # pixels moved this frame
	position.x += direction * step
	travelled += step
	if travelled >= max_distance:
		queue_free()

func _on_area_entered(area: Area2D) -> void:  # hit an enemy
	if area.is_in_group("enemy_hurtbox"):
		area.get_parent().take_damage(damage)
		queue_free()

func _on_body_entered(_body: Node2D) -> void: # hit a wall / the ground
	queue_free()
"""
func _on_interactable_area_body_entered(body: Node2D) -> void:
	player = body
	player.collect(item, false)
	index = player.inv.index(item)
	if index == 0:
		set_process(true)
		player.set_damage(item.damage)
		print("item damage : ", item.damage)
		print("The new value of damage is ", player.damage)
	queue_free()"""
