extends Panel
 
signal selected(craft, node)

var craft : Craft:
	set(value):
		craft = value
		%Name.text = value.name
		%Product.texture = value.icon
		var boxes = %items.get_children()
		var needed = value.items_needed.keys()
		if needed.size() == 2:
			%items/items_needed.tooltip_text = needed[0].name
			%items/items_needed2.tooltip_text = needed[1].name
		if needed.size() == 3:
			%items/items_needed.tooltip_text = needed[0].name
			%items/items_needed2.tooltip_text = needed[1].name
			%items/items_needed3.tooltip_text = needed[2].name
		if needed.size() == 4:
			%items/items_needed.tooltip_text = needed[0].name
			%items/items_needed2.tooltip_text = needed[1].name
			%items/items_needed3.tooltip_text = needed[2].name
			%items/items_needed4.tooltip_text = needed[3].name
		%Product.tooltip_text = value.name
		for i in range(boxes.size()):
			if i < needed.size():
				boxes[i].visible = true
				boxes[i].texture = needed[i].texture
				boxes[i].get_node("amount").text = str(value.items_needed[needed[i]])
			else:
				boxes[i].visible = false   # hidden boxes take no space
#		for item in needed:
#			tooltip_text = item.name

func _make_custom_tooltip(for_text: String) -> Object:
	var label := Label.new()
	label.text = for_text
	label.add_theme_font_size_override("font_size", 8)
	return label

 
func _on_gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			selected.emit(craft, self)
