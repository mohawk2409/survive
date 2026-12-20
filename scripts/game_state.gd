extends Node
## Autoload "GameState" (Project Settings > Globals > Autoload).
## An autoload is created once when the game starts and is NEVER destroyed by
## change_scene_to_file(), so it is where we keep everything that must survive
## going from one scene to another.
const GAME = "res://scenes/game.tscn"
const HOUSE = "res://scenes/room_1_house_1.tscn"
const scenes = [GAME, HOUSE]
# ---- player stats (copied from the Player when leaving a scene)
var has_saved := false
var health := 3
var max_health := 3
var damage := 1
var upgrade_speed := 1.0
var coins := 0

var save_dict = {}
# ---- what happened in each scene, by scene file then node path:
#  { "res://scenes/game.tscn": { "coin3": true, "Enemy2": true } }
var removed := {}   # picked up / killed -> deleted when the scene loads again
var opened := {}    # chests already opened
var dropped := {}
var _next_drop_id := 0
# where to put the player in the next scene (path of a Marker2D in that scene)
var spawn_at := NodePath("")

## Use this instead of get_tree().change_scene_to_file()
func go_to(scene_path: String, spawn: NodePath) -> void:
	_save_from(get_tree().current_scene)
	spawn_at = spawn
	get_tree().call_deferred("change_scene_to_file", scene_path)

func custom_save():
	var file = FileAccess.open("res://save/save.txt",FileAccess.WRITE)
	for node in scenes:
		save_dict.add({"node": node, 
			"health": health,
			"max_health": max_health,
			"damage" : damage,
			"upgrade_speed": upgrade_speed,
			"coins" :coins,
			"removed": removed,
			"opened": removed,
			"dropped": dropped,
			"spawn_at": spawn_at}
			)
		print(file)
		print(save_dict)
		var result = file.store_string(JSON.stringify(save_dict))
		
		file = null
		var scene = get_node_or_null(node)
		if scene:
			_save_from(scene)
		print("the scene is well saved")
	
"""
func save_game():
	save_game.open("user://savegame.save", File.WRITE)
	var save_nodes = get_tree().get_nodes_in_group("Persist")
	for i in save_nodes:
		var node_data = i.call("save");
		save_game.store_line(to_json(node_data))
	save_game.close()
"""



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
	for node in scenes:
		var key = node
		for path in removed.get(key, {}):
			var n := scene.get_node_or_null(path)
			if n:
				n.free()
		for path in opened.get(key, {}):
			var n := scene.get_node_or_null(path)
			if n and n.has_method("set_opened"):
				n.set_opened()
		for d in dropped.get(key, []):           # put back what the player dropped here
			var n: Node2D = load(d.scene).instantiate()
			n.set_meta("drop_id", d.id)
			scene.add_child(n)
			n.global_position = d.pos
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



func mark_removed(node: Node) -> void:
	var scene := get_tree().current_scene
	if node.has_meta("drop_id"):
		# an item the player dropped: it is not part of the .tscn, so there is
		# nothing to delete next time -> just forget it instead of using "removed"
		var id = node.get_meta("drop_id")
		var key := scene.scene_file_path
		dropped[key] = dropped.get(key, []).filter(func(d): return d.id != id)
		return
	removed.get_or_add(scene.scene_file_path, {})[str(scene.get_path_to(node))] = true
## Call this right after a dropped item was added to the level and placed.
func mark_added(node: Node2D) -> void:
	var scene := get_tree().current_scene
	_next_drop_id += 1
	node.set_meta("drop_id", _next_drop_id)   # its ID card, read back by mark_removed()
	dropped.get_or_add(scene.scene_file_path, []).append({
		"id": _next_drop_id,
		"scene": node.scene_file_path,       # e.g. res://scenes/items/stick.tscn
		"pos": node.global_position,
	})

func mark_opened(node: Node) -> void:
	var scene := get_tree().current_scene
	opened.get_or_add(scene.scene_file_path, {})[str(scene.get_path_to(node))] = true
