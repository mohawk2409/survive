extends Control
@onready var label: Label = $Label
var damage: int = 0
func set_damage():
	damage = 1
	label.text = str(damage)
	

func update_damage(value: int):
	damage += value
	label.text = str(damage)
