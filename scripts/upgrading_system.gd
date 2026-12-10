extends Control
const craft_slot_node: PackedScene = preload("res://scenes/crafting_slot.tscn")
const queue_slot_node: PackedScene = preload("res://scenes/queue_slot.tscn")
@onready var inv_ui: Control = $"../../CanvasLayer/Control"
const HEART = preload("uid://o1cfludoxv82")
const COIN = preload("uid://jyx12110wp6c")
const UPGRADE = preload("uid://mi06kijcrvri")
const BOOT = preload("uid://dahvup4c1or3n")
@onready var game: Node2D = $"../.."
@export var crafts: Array[Craft]:
	set(value):
		crafts = value
		if craft_container:
			free_slots()
			load_recipes()


@export var craft_container : VBoxContainer
@export var queue : VBoxContainer
var player = null
var selected_craft: Craft
var selected_rect: Rect2
var is_open = false

func _ready():
	player = get_tree().get_first_node_in_group("player")
	free_slots()
	load_recipes()
func _draw():
	draw_rect(selected_rect, Color.WHITE, false, 1)

func load_recipes():
	for craft in crafts:
		var craft_slot = craft_slot_node.instantiate()
		craft_container.add_child(craft_slot)
		craft_slot.craft = craft
		craft_slot.selected.connect(selection)

func free_slots():
	for slot in craft_container.get_children():
		slot.free()

func selection(item : Craft, node : Panel):
	selected_craft = item
	selected_rect = Rect2(node.global_position, node.size)
	queue_redraw()
	print(item.name)

func _on_button_pressed() -> void:
	if not selected_craft:
		return
 
	if COIN in selected_craft.items_needed:
		if selected_craft.items_needed[COIN] == null:
			return
		else:
			var amount_needed = selected_craft.items_needed[COIN]
			var amount = game.count_coins
			if amount_needed > amount:
				print("Not Enough Coins")
				return
			else:
				print("i'm updating the coin value")
				game.update_coins(amount_needed)
	
	elif not inv_ui.check_items_needed(selected_craft.items_needed):
		print("Not Enough Items")
		return

	inv_ui.use_items_needed(selected_craft.items_needed)
 
	queue_item(selected_craft)
	
func queue_item(item : Craft):
	if item == null:
		return
 
	var queue_slot = queue_slot_node.instantiate()
	queue.add_child(queue_slot)
	queue_slot.craft = item
	queue_slot.completed.connect(finished_crafting)

func finished_crafting(item : Craft, node : Panel):
	if item == null:
		return
	if item.product is Weapon:
		inv_ui.add_item(item.product, item.product_amount, true)
	elif item.product == UPGRADE:
		if item.name == "health":
			player.max_health += 1
			game.upgradeHearts_g()
		elif item.name == "boot":
			player.upgrade_speed()
			print("boot !")
	else:
		inv_ui.add_item(item.product, item.product_amount)
	node.queue_free()
	print(item.name +" added.")

func open():
	visible = true
	is_open = true

func close():
	visible = false
	is_open = false
