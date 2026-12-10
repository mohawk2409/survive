extends StaticBody2D

var is_opened = false
@export var items: Dictionary[InvItem, int] = {}
@onready var animations: AnimationPlayer = $AnimationPlayer
@onready var item_end_pos: Vector2 = $ItemEnd.position
@onready var item_start_pos: Vector2 = $ItemStart.position
const ARROW = preload("uid://b6b7c3mpysrfp")

func interact(interacter: Node2D) -> void:
	var inventory = interacter.get("inv")
	if !inventory || inventory is not  Inv: return
	if is_opened == false:
		animations.play("opening")
		is_opened = true
		await animations.animation_finished
		spawn_and_collect(interacter)
		GameState.mark_opened(self)

func spawn_and_collect(interacter: Node2D) -> void:
	for i: InvItem in items:
		for a in range(items[i]):
			var sprite := Sprite2D.new()
			sprite.texture = i.texture
			sprite.scale = Vector2(0.5,0.5)
			sprite.position = item_start_pos
			add_child(sprite)
			
			var tween = create_tween()
			tween.tween_property(sprite,"position", item_end_pos,0.2)
			await tween.finished
			
			var tween_collect = create_tween()
			tween_collect.tween_property(sprite,"global_position", interacter.global_position,0.2)
			tween_collect.tween_callback(func():
				sprite.queue_free()
				if i is Weapon and i != ARROW:
					interacter.inv.insert(i, true)
				elif i is InvItem:
					interacter.inv.insert(i)
				)


func set_opened() -> void:
	is_opened = true
	animations.play("opening")
	animations.seek(animations.current_animation_length, true)
