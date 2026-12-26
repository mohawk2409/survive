extends CharacterBody2D
@onready var area_2d: Area2D = $Area2D
const KNIFE = preload("uid://bfj51yrnfqs1o")
const GUN = preload("uid://euq33tito8a7")
const AttackingZone = preload("uid://gtxy6x64q3b")
const PIPE = preload("uid://dsoqmpolunhj7")
const BOW = preload("uid://cr0bn43p8iyku")
const ARROW = preload("uid://b6b7c3mpysrfp")
const BULLET = preload("uid://br8ginhq2ev8d")
const LIFE_POTION = preload("uid://dw0r06xno11gv")
var weapon = null
@onready var timer: Timer = $Timer
#@onready var colorRect : ColorRect = $"../ColorRect"
var speed = 300 #200.0 
var upgradeSpeed = 1
var JUMP_VELOCITY = -400.0
var damage = 1
var health: int = 4
var max_health: int = 4
@onready var collision_shape_2d: CollisionShape2D = $Area2D/CollisionShape2D

#Inventory 
@export var inv: Inv
var zero_gravity = false
var is_attacking = false
@onready var inv_ui: Control = $"../CanvasLayer/Control"
@onready var damage_ui: Control = $"../CanvasLayer/Control/damage"

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
func _enter_tree():
	add_to_group("player")

func _ready():
	_enter_tree()
	animated_sprite_2d.animation_finished.connect(_on_animation_finished)
	inv.update.connect(update_damage_from_inventory)
	update_damage_from_inventory.call_deferred()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity()*1.5 * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")		
	if direction < 0:
		animated_sprite_2d.flip_h = true
		collision_shape_2d.position = Vector2(-12,-16)
	elif direction > 0:
		animated_sprite_2d.flip_h = false
		collision_shape_2d.position = Vector2(-12* (-direction),-16)

	if Input.is_action_just_pressed("attack"):
		is_attacking = true
		if inv.slots[0].item == KNIFE:
			animated_sprite_2d.play("attack_knife")
		elif inv.slots[0].item == GUN:
			animated_sprite_2d.play("attack_gun")
			if inv.count_item(BULLET) > 0:
				animated_sprite_2d.play("attack_gun")
				BULLET.attack(self, BULLET, inv.count_item(BULLET))
			else:
				print("No arrows")
				is_attacking = false   # nothing played, so don't stay stuck
		elif inv.slots[0].item == PIPE:
			animated_sprite_2d.play("attack_pipe")
		elif inv.slots[0].item == BOW:
			if inv.count_item(ARROW) > 0:
				animated_sprite_2d.play("attack_bow")
				ARROW.attack(self, ARROW, inv.count_item(ARROW))
			else:
				print("No arrows")
				is_attacking = false   # nothing played, so don't stay stuck
		else:
			animated_sprite_2d.play("attack_1")
		collision_shape_2d.visible = true
		for area in area_2d.get_overlapping_areas():
			if area.is_in_group("enemy_hurtbox"):
				area.get_parent().enemy_take_damage(damage)
	if Input.is_action_just_pressed("fly"):
		if inv.slots[0].item == LIFE_POTION:
			if health < max_health:
				inv.remove_item(LIFE_POTION,1)
				health += 1
				heal_taken()
	if Input.is_action_just_pressed("die"):
		inv_ui.drop_items()
		get_tree().call_deferred("change_scene_to_file", "res://scenes/died_menu.tscn")
	if not is_attacking:
		if is_on_floor():
			if direction == 0 and inv.slots[0].item == KNIFE: # Verify if 
				animated_sprite_2d.play("Knife_Idle")
			elif direction == 0 and inv.slots[0].item == GUN: # Verify if 
				animated_sprite_2d.play("Gun_Idle")
			elif direction == 0 and inv.slots[0].item == PIPE: # Verify if 
				animated_sprite_2d.play("Pipe_Idle")
			elif direction == 0 and inv.slots[0].item == BOW: # Verify if 
				animated_sprite_2d.play("Bow_Idle")
			elif direction == 0:
				animated_sprite_2d.play("Idle")
			else:
				animated_sprite_2d.play("Run")
		else:
			animated_sprite_2d.play("Jump")
	if is_attacking and (
		Input.is_action_just_pressed("move_left")
		or Input.is_action_just_pressed("move_right")
		or Input.is_action_just_pressed("jump")
	):
		is_attacking = false	

	if direction:
		velocity.x = direction * speed*upgradeSpeed*0.75
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide()

func _on_animation_finished():
	if animated_sprite_2d.animation.begins_with("attack"):
		is_attacking = false

func collect(item, is_not_stackable = false):
	inv.insert(item,is_not_stackable)

func get_health():
	return health


func set_damage(value: int):
	damage = value
	damage_ui.update_damage(value)

func setww(value: bool) -> void:
	inv_ui.setww(value)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		print("Enemy hit: ", body.name)

func take_damage(value: int):
	print(health, " here ?")
	var colorRect = get_tree().get_first_node_in_group("damage_flash")
	if colorRect:
		colorRect.damage_taken()
		print(colorRect)
	health -= value
	if health <= 0:
		inv_ui.drop_items()
		print("i'm dead")
		get_tree().call_deferred("change_scene_to_file", "res://scenes/died_menu.tscn")
		

func upgrade_speed():
	upgradeSpeed += 0.2

func heal_taken():
	modulate = Color(0,1,0,0.8)
	timer.start()

func update_damage_from_inventory() -> void:
	var item = inv.slots[0].item
	var new_damage := 1                                # bare hands
	if item == BOW:
		new_damage = ARROW.damage if inv.count_item(ARROW) > 0 else item.damage
	elif item is Weapon:
		new_damage = item.damage
	set_damage(new_damage)

func _on_timer_timeout() -> void:
	modulate = Color(1,1,1,1)
