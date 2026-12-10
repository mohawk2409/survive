extends Node
## Autoload "GameState" (Project Settings > Globals > Autoload).
## An autoload is created once when the game starts and is NEVER destroyed by
## change_scene_to_file(), so it is where we keep everything that must survive
## going from one scene to another.

# ---- player stats (copied from the Player when leaving a scene)
var has_saved := false
var health := 3
var max_health := 3
var damage := 1
var upgrade_speed := 1.0
var coins := 0

# ---- what happened in each scene, by scene file then node path:
#  { "res://scenes/game.tscn": { "coin3": true, "Enemy2": true } }
var removed := {}   # picked up / killed -> deleted when the scene loads again
var opened := {}    # chests already opened

# where to put the player in the next scene (path of a Marker2D in that scene)
var spawn_at := NodePath("")


## Use this instead of get_tree().change_scene_to_file()
func go_to(scene_path: String, spawn: NodePath) -> void:
	_save_from(get_tree().current_scene)
	spawn_at = spawn
	get_tree().call_deferred("change_scene_to_file", scene_path)


func _save_from(scene: Node) -> void:
	var player = scene.get_node_or_null("Player")
	if player:
		health = player.health
		max_health = player.max_health
		damage = player.damage
		upgrade_speed = player.upgradeSpeed
	if "count_coins" in scene:
		coins = scene.count_coins
	has_saved = true


## Called by game.gd at the start of _ready() of every level scene.
func restore(scene: Node) -> void:
	var key := scene.scene_file_path
	for path in removed.get(key, {}):
		var n := scene.get_node_or_null(path)
		if n:
			n.free()
	for path in opened.get(key, {}):
		var n := scene.get_node_or_null(path)
		if n and n.has_method("set_opened"):
			n.set_opened()
	if not has_saved:
		return   # very first scene of the game: keep the values from the editor
	var player = scene.get_node_or_null("Player")
	if player:
		player.health = health
		player.max_health = max_health
		player.damage = damage
		player.upgradeSpeed = upgrade_speed
		if spawn_at != NodePath(""):
			var marker := scene.get_node_or_null(spawn_at)
			if marker:
				player.global_position = marker.global_position
	if "count_coins" in scene:
		scene.count_coins = coins
		scene.score.handle_gain_coins(coins)


## Call this just before queue_free() on anything that must not come back
## (coin, item on the ground, dead enemy...).
func mark_removed(node: Node) -> void:
	var scene := get_tree().current_scene
	removed.get_or_add(scene.scene_file_path, {})[str(scene.get_path_to(node))] = true


## Call this when a chest is opened.
func mark_opened(node: Node) -> void:
	var scene := get_tree().current_scene
	opened.get_or_add(scene.scene_file_path, {})[str(scene.get_path_to(node))] = true
