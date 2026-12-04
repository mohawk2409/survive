class_name BowWeapon extends Weapon

const ARROW_PROJECTILE = preload("res://scenes/arrow_projectile.tscn")

@export var arrow_item: InvItem

func attack(player: CharacterBody2D, arrow: InvItem, amount: int) -> void:
	var inv: Inv = player.inv
	arrow_item = arrow
	if inv.count_item(arrow_item) == 0:
		print("No arrows ")
		return
	inv.remove_item(arrow_item, 1)

	var projectile = ARROW_PROJECTILE.instantiate()
	projectile.direction = -1 if player.animated_sprite_2d.flip_h else 1
	projectile.damage = damage
	projectile.global_position = player.global_position + Vector2(12 * projectile.direction, -23)
	player.get_parent().add_child(projectile)
