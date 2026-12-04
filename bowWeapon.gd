class_name BowWeapon extends Weapon

@export var arrow_item: InvItem
@export var bowWeapon: BowWeapon
var range: int = 300 # it's in pixel
var player = null
var speed: int = 300

func attack(player: CharacterBody2D,arrow:InvItem, amount: int) -> void:
	player = player
	var inv: Inv = player.inv
	arrow_item = arrow
	if inv.count_item(arrow_item) == 0:
		print("No arrows ")
		return
	else:
		print("I attack with ", name)
		inv.remove_item(arrow_item, 1)
		print("I have ", amount, " number of arrows")
	
func _process(delta: float) -> void:
	print("?")
	self.position = player.global_position
	self.position += (Vector2.RIGHT*speed) * delta

func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	set_process(false)
	queue_free()
