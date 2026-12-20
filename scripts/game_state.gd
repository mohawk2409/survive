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
const SAVE_PATH := "user://save.txt"
const PLAYER_INV: Inv = preload("res://inventory/player_inv.tres")

var load_position = null
const GAME = "res://scenes/game.tscn"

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

func _inventory_to_data() -> Array:
	var out := []
	for s in PLAYER_INV.slots:
		out.append({"item": s.item.resource_path if s.item else "", "amount": s.amount})
	return out


func _inventory_from_data(data: Array) -> void:
	for i in min(data.size(), PLAYER_INV.slots.size()):
		var path: String = data[i].item
		PLAYER_INV.slots[i].item = load(path) if path != "" else null
		PLAYER_INV.slots[i].amount = data[i].amount
	PLAYER_INV.update.emit()

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> void:
	var scene := get_tree().current_scene
	_save_from(scene) 
	var player = scene.get_node_or_null("Player")
	var data := {
		"version": 1,
		"scene": scene.scene_file_path,
		"player_pos": player.global_position if player else Vector2.ZERO,
		"health": health,
		"max_health": max_health,
		"damage": damage,
		"upgrade_speed": upgrade_speed,
		"coins": coins,
		"removed": removed,
		"opened": opened,
		"dropped": dropped,
		"next_drop_id": _next_drop_id,
		"inventory": _inventory_to_data(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Cannot write the save: " + error_string(FileAccess.get_open_error()))
		return
	file.store_string(var_to_str(data))
	file.close()
	print("Game saved in ", ProjectSettings.globalize_path(SAVE_PATH))


func load_game() -> void:
	if not has_save():
		return
	var data = str_to_var(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("The save file is damaged")
		return
	health = data.health
	max_health = data.max_health
	damage = data.damage
	upgrade_speed = data.upgrade_speed
	coins = data.coins
	removed = data.removed
	opened = data.opened
	dropped = data.dropped
	_next_drop_id = data.next_drop_id
	_inventory_from_data(data.inventory)
	has_saved = true                        # so restore() applies these values
	spawn_at = NodePath("")
	load_position = data.player_pos         # used once by restore()
	get_tree().change_scene_to_file(data.scene)

func new_game() -> void:
	has_saved = false
	health = 3
	max_health = 3
	damage = 1
	upgrade_speed = 1.0
	coins = 0
	removed = {}
	opened = {}
	dropped = {}
	_next_drop_id = 0
	spawn_at = NodePath("")
	load_position = null
	for s in PLAYER_INV.slots:
		s.item = null
		s.amount = 0
	PLAYER_INV.update.emit()
	get_tree().change_scene_to_file(GAME)


"""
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
	var key := scene.scene_file_path        # only what happened in THIS scene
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
		if load_position != null:            # loading a save: exact saved position
			player.global_position = load_position
			load_position = null
		elif spawn_at != NodePath(""):       # coming through a door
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
