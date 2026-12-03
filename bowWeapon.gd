class_name BowWeapon extends Weapon

@export var bowWeapon: BowWeapon
var range: int = 300 # it's in pixel


func attack(player: CharacterBody2D, amount: int) -> void:
	print("I attack with ", name)
	print("I have ", amount, " number of arrows")
	
