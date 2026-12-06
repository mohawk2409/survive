extends HBoxContainer

@onready var HeartGuiClass = preload("res://scenes/full_heart.tscn")

func setMaxHearts(max: int): 
	for i in range(max):
		var heart = HeartGuiClass.instantiate()
		add_child(heart)

func updateHearts(currentHealth: int):
	var hearts = get_children()
	for i in range(currentHealth):
		hearts[i].update(true)
	for i in range(currentHealth, hearts.size()):
		hearts[i].update(false)

func upgradeHearts():
	var heart = HeartGuiClass.instantiate()
	var sprite = heart.get_children()
	sprite.frame = 0
	add_child(heart)
	
