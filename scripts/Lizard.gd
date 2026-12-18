extends Node2D

@export var enemy: Enemy_class
const SPEED = 60
var direction: Vector2 = Vector2(1,1)
@onready var game: Node2D = $"../.."
@onready var node_2d: Node2D = $"."
const KILLZONE_OFFSET = Vector2(7,1)
var player = null
var health: int
@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var progress_bar: ProgressBar = $ProgressBar

var ray_cast_down_left = null
var ray_cast_down_right = null
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready():
	print(enemy.health)
	health = enemy.health
	player = get_tree().get_first_node_in_group("player")
	set_direction(direction[0])
	animated_sprite_2d.sprite_frames = enemy.sprite_frames
	animated_sprite_2d.play("default")   # or "walk", whatever you named it
	ray_cast_down_left = $RayCastDownLeft
	ray_cast_down_right = $RayCastDownRight
	progress_bar.value = health
	progress_bar.max_value = health
	progress_bar.visible = false

func _physics_process(delta: float) -> void:
	if direction[0] == 1:
		# Il va à droite : mur à droite ou vide à droite -> demi-tour
		if ray_cast_right.is_colliding() or not ray_cast_down_right.is_colliding():
			set_direction(-1)
	else:
		# Il va à gauche : mur à gauche ou vide à gauche -> demi-tour
		if ray_cast_left.is_colliding() or not ray_cast_down_left.is_colliding():
			set_direction(1)
	position.x += SPEED * delta * direction[0]

func set_direction(new_direction: int) -> void:
	direction[0] = new_direction
	animated_sprite_2d.flip_h = (direction[0] == 1)
	# Valeur absolue calculée à partir de la direction, jamais "= -position"

func enemy_take_damage(amount: int) -> void:
	print("amount: ", amount)
	health -= amount
	progress_bar.value = health
	#progress_bar.visible = true
	progress_bar.visible = true
	progress_bar.modulate = Color(1,0,0,0.8)
	#timer_progress_bar.start()
	
	queue_redraw()
	print("health: ", enemy.health)
	if health <= 0:
		print("The enemy is dead")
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
	timer.start()
func _on_timer_timeout() -> void:
	modulate = Color(1,1,1)
