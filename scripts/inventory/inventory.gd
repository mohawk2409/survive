extends Resource

class_name Inv

signal update 

var holding_item = null
@export var slots: Array[InvSlot]

func insert(item : InvItem, is_not_stackable: bool = false):
	var itemslots = slots.slice(1, slots.size()).filter(func(slot): return slot.item == item)
	if !itemslots.is_empty() and !is_not_stackable:
		itemslots[0].amount += 1
	else:
		var emptyslots = slots.slice(1, slots.size()).filter(func(slot): return slot.item == null)
		if !emptyslots.is_empty():
			emptyslots[0].item = item
			emptyslots[0].amount = 1
	update.emit()

func index(item : InvItem):
	for i in range(len(slots)):
		if slots[i].item == item:
			return i

func remove_item(item : InvItem, amount : int = 1):
	for slot in slots:
		if amount <= 0:
			break
		if slot.item == item:
			var taken: int = min(slot.amount, amount)
			slot.amount -= taken
			amount -= taken
			if slot.amount <= 0:      # empty the slot completely
				slot.item = null
				slot.amount = 0
	update.emit()

func count_item(item: InvItem):
	var total := 0
	for s in slots:
		if s.item == item:
			total += s.amount
	return total

func remove_from_slot_index(index: int, amount: int = 1) -> void:
	var s := slots[index]
	s.amount -= amount
	if s.amount <= 0:
		s.item = null
		s.amount = 0
	update.emit()

func remove_from_slot(slot: InvSlot, amount: int = 1) -> void:
	var s := slot
	s.amount -= amount
	if s.amount <= 0:
		s.item = null
		s.amount = 0
	update.emit()

func find(item: InvItem):
	for slot in slots:
		if slot.item == item:
			return true
	return false
