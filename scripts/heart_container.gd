extends HBoxContainer

@onready var HeartGuiClass = preload("res://scenes/full_heart.tscn")

func setMaxHearts(max: int): 
	for i in range(max):
		var heart = HeartGuiClass.instantiate()
		add_child(heart)

func updateHearts(currentHealth: int):
	var hearts = get_children()
	for i in range(currentHealth):
		hearts[i].update(i < currentHealth)
	for i in range(currentHealth, hearts.size()):
		hearts[i].update(false)

func upgradeHearts():
	add_child(HeartGuiClass.instantiate())
