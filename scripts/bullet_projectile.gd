extends Area2D

@export var speed: float = 300.0
@export var max_distance: float = 300.0
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
var direction: int = 1   # 1 = right, -1 = left
const COLLISION_OFFSET = Vector2(0.374,-0.004)
var damage: int = 2
var travelled: float = 0.0

func _ready() -> void:
	$Sprite2D.flip_h = direction < 0          # point the arrow the right way

func _physics_process(delta: float) -> void:
	var step := speed * delta                 # pixels moved this frame
	rotation_degrees = 90*direction
	collision_shape_2d.rotation_degrees = -90 * direction

	position.x += direction * step
	travelled += step
	if travelled >= max_distance:
		queue_free()

func _on_area_entered(area: Area2D) -> void:  # hit an enemy
	if area.is_in_group("enemy_hurtbox"):
		area.get_parent().enemy_take_damage(damage)
		queue_free()

func _on_body_entered(body: Node2D) -> void: # hit a wall / the ground
	if body.name == "enemy":
		print("enemy touched")
	else:
		print("wall touched")
	print(body.name)
	queue_free()
