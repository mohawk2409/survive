extends ColorRect
@onready var timer: Timer = $Timer

func damage_taken():
	print("damage_taken has been called")
	modulate = Color(1,0,0,0.25)
	timer.start()

func _on_timer_timeout() -> void:
	modulate = Color(1,0,0,0)
	print("this function is called")
