extends Node2D

const Scores = preload("uid://c0hxu03wlcdic")
@onready var score: Control = $CanvasLayer/Control/Score
@onready var collision_shape_2d_2: CollisionShape2D = $killzone/CollisionShape2D2
@onready var hearts_container: HBoxContainer = $CanvasLayer/Control/hearts_container
@onready var player: CharacterBody2D = $Player
@onready var damage_container: Control = $CanvasLayer/Control/damage

@export var item: InvItem

var count_coins = 0;

func _ready():
	GameState.restore(self)
	hearts_container.setMaxHearts(player.max_health)
	hearts_container.updateHearts(player.health)
	damage_container.set_damage()

func _process(_delta: float) -> void:
	hearts_container.updateHearts(player.health)

func handle_coins(value):
	count_coins +=value
	score.handle_gain_coins(count_coins)

func update_coins(value):
	count_coins -=value
	score.handle_gain_coins(count_coins)

func upgradeHearts_g():
	hearts_container.upgradeHearts()
	hearts_container.updateHearts(player.health)

func load_scene(game, player):
	print("I'm loading the other scene")
	load_scene(self,player)


func _on_for_changing_body_entered(body: Node2D) -> void:
	print("i'm entering in another scene")
