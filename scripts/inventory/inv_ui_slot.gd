class_name InvUISlot
extends Panel
@onready var item_visual: Sprite2D = $CenterContainer/Panel/item_display
@onready var amount_text: Label = $CenterContainer/Panel/Label
var holding_item = null

func update(slot: InvSlot):
	if !slot.item:
		item_visual.visible = false
		amount_text.visible = false
		tooltip_text = ""
	else:
		item_visual.visible = true
		item_visual.texture = slot.item.texture
		tooltip_text = slot.item.name
		if slot.amount > 1:
			amount_text.visible = true
		amount_text.text = str(slot.amount)


func _make_custom_tooltip(for_text: String) -> Object:
	var label := Label.new()
	label.text = for_text
	label.add_theme_font_size_override("font_size", 8)
	return label
	
