class_name BowWeapon extends Weapon

const ARROW_PROJECTILE = preload("res://scenes/arrow_projectile.tscn")
const BULLET_PROJECTILE = preload("res://scenes/bullet_projectile.tscn")

#@export var item: InvItem
var projectile = null

func attack(player: CharacterBody2D, item: InvItem, amount: int) -> void:
	var inv: Inv = player.inv
	if item.name == "bullet":
		if inv.count_item(item) == 0:
			print("No bullets ")
			return
		inv.remove_item(item, 1)
		projectile = BULLET_PROJECTILE.instantiate()
	if item.name == "arrow":
		if inv.count_item(item) == 0:
			print("No arrows ")
			return
		inv.remove_item(item, 1)
		projectile = ARROW_PROJECTILE.instantiate()
	projectile.direction = -1 if player.animated_sprite_2d.flip_h else 1
	projectile.damage = damage
	projectile.global_position = player.global_position + Vector2(12 * projectile.direction, -23)
	player.get_parent().add_child(projectile)
