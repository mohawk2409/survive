extends Node2D

@export var enemy: Enemy_class
const SPEED = 60
var direction: Vector2 = Vector2(1,1)
@onready var game: Node2D = $"../.."
@onready var node_2d: Node2D = $"."
const KILLZONE_OFFSET = Vector2(7,1)
var player = null
var health: int
var bat_range: int 
var spawn_point = null
var just_entered: bool = false
@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
var ray_cast_down_left = null
var ray_cast_down_right = null
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
func _ready():
	health = enemy.health
	player = get_tree().get_first_node_in_group("player")
	set_direction(direction[0])
	bat_range = enemy.move_range
	animated_sprite_2d.sprite_frames = enemy.sprite_frames
	animated_sprite_2d.play("idle")
	spawn_point = global_position

	
func _physics_process(delta: float) -> void:
	var step := SPEED * delta          # distance the bat can fly this frame
	if player.global_position.distance_to(spawn_point) < bat_range:
		just_entered = true
	if player.global_position.distance_to(spawn_point) > bat_range or just_entered == false: #go back to the spawn point
		just_entered = false
		if global_position.distance_to(spawn_point) <= step:
			# closer than one step: land exactly on the spot and stop,
			# instead of jumping over it back and forth every frame
			rotation = 0
			animated_sprite_2d.flip_v = false
			return
		direction = (spawn_point - global_position).normalized()
		global_position += step * direction
		look_at(spawn_point)
	elif just_entered: #Be closer to the player
		direction = (player.global_position - global_position).normalized()
		global_position += step * direction
		look_at(player.global_position)
	animated_sprite_2d.flip_h = false
	animated_sprite_2d.flip_v = direction.x < 0   # keep it upright when it flies to the left	

func set_direction(new_direction: int) -> void:
	direction[0] = new_direction
	animated_sprite_2d.flip_h = (direction[0] == 1)
	# Valeur absolue calculée à partir de la direction, jamais "= -position"
func enemy_take_damage(amount: int) -> void:
	print("amount: ", amount)
	health -= amount
	queue_redraw()
	print("health: ", enemy.health)
	if health <= 0:
		GameState.mark_removed(self)
		queue_free()
		game.handle_coins(3)
	show_hitbox = not show_hitbox
	queue_redraw()

func _on_killzone_body_entered(body: Node2D) -> void:
	if body == player:
		player.take_damage(enemy.damage)

@onready var hurtbox: CollisionShape2D = $Area2D/Hurtbox

var debug_color := Color(1, 0, 0, 0.4)
var show_hitbox := false
@onready var timer: Timer = $Timer

func _draw():
	if not show_hitbox:
		return
	modulate = Color(1,0,0)
	timer.start(0.1)
func _on_timer_timeout() -> void:
	modulate = Color(1,1,1)
