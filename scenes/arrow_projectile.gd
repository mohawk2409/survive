extends Area2D

@export var speed: float = 300.0
@export var max_distance: float = 300.0

var direction: int = 1   # 1 = right, -1 = left
var damage: int = 1
var travelled: float = 0.0

func _ready() -> void:
	$Sprite2D.flip_h = direction < 0          # point the arrow the right way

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
