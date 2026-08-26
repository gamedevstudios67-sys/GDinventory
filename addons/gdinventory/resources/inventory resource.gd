class_name InventoryResource
extends Resource

signal inventory_changed

@export var slots: Array[ItemResource] = []:
	set(value):
		slots = value
		_sync_amounts()

var amounts: Array[int] = []

func _sync_amounts() -> void:
	amounts.resize(slots.size())

func setup(size: int) -> void:
	slots.resize(size)
	_sync_amounts()
	for i in range(size):
		slots[i] = null
		amounts[i] = 0

func add_item(item: ItemResource, amount: int = 1) -> bool:
	if not item:
		return false

	_sync_amounts()

	# 1. Try stacking into existing slots
	if item.is_stackable:
		for i in range(slots.size()):
			if slots[i] == item and amounts[i] < item.max_stack:
				var space = item.max_stack - amounts[i]
				var add_amount = min(space, amount)
				amounts[i] += add_amount
				amount -= add_amount
				if amount <= 0:
					inventory_changed.emit()
					return true

	# 2. Add to first empty slot
	for i in range(slots.size()):
		if slots[i] == null:
			slots[i] = item
			amounts[i] = amount
			inventory_changed.emit()
			return true

	return false # Inventory full

func swap_or_merge_slots(from_idx: int, to_idx: int) -> void:
	_sync_amounts()

	if from_idx < 0 or from_idx >= slots.size() or to_idx < 0 or to_idx >= slots.size():
		return

	if from_idx == to_idx or slots[from_idx] == null:
		return

	var from_item = slots[from_idx]
	var from_amount = amounts[from_idx]
	var to_item = slots[to_idx]
	var to_amount = amounts[to_idx]

	# MERGE STACKS
	if to_item != null and from_item == to_item and from_item.is_stackable:
		var space = to_item.max_stack - to_amount
		if space > 0:
			var transfer = min(space, from_amount)
			amounts[to_idx] += transfer
			amounts[from_idx] -= transfer
			
			if amounts[from_idx] <= 0:
				slots[from_idx] = null
				amounts[from_idx] = 0
				
			inventory_changed.emit()
			return

	# SWAP OR MOVE
	slots[to_idx] = from_item
	amounts[to_idx] = from_amount

	slots[from_idx] = to_item
	amounts[from_idx] = to_amount

	inventory_changed.emit()
