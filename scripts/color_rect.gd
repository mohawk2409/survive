extends ColorRect
@onready var timer: Timer = $Timer

func damage_taken():
	modulate = Color(1,0,0,0.25)
	print("j'ai été appelé")
	timer.start()

func _on_timer_timeout() -> void:
	modulate = Color(1,0,0,0)
