extends Panel
 
signal selected(craft, node)
 
var craft : Craft:
	set(value):
		craft = value
		%Name.text = value.name
		%Product.texture = value.icon
		var boxes = %items.get_children()
		var needed = value.items_needed.keys()
		for i in range(boxes.size()):
			if i < needed.size():
				boxes[i].visible = true
				boxes[i].texture = needed[i].texture
				boxes[i].get_node("amount").text = str(value.items_needed[needed[i]])
			else:
				boxes[i].visible = false   # hidden boxes take no space
 
 
func _on_gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			selected.emit(craft, self)
