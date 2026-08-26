@tool
class_name InventoryGridNode
extends Control

@export var inventory: InventoryResource:
	set(value):
		if inventory == value:
			return

		if inventory and is_instance_valid(inventory):
			if "inventory_changed" in inventory and inventory.inventory_changed.is_connected(_update_grid):
				inventory.inventory_changed.disconnect(_update_grid)

		inventory = value

		if inventory and is_instance_valid(inventory) and not Engine.is_editor_hint():
			if "inventory_changed" in inventory:
				if not inventory.inventory_changed.is_connected(_update_grid):
					inventory.inventory_changed.connect(_update_grid)

		_setup_grid()

@export var slot_scene: PackedScene

func get_grid_container() -> GridContainer:
	var containers = find_children("*", "GridContainer", true, false)
	if containers.size() > 0:
		return containers[0] as GridContainer
	return null

func _get_configuration_warnings() -> PackedStringArray:
	var warnings = PackedStringArray()
	if get_grid_container() == null:
		warnings.append("InventoryGridNode requires a GridContainer child node to manage the inventory slot layout.")
	return warnings

func _notification(what: int) -> void:
	if what == NOTIFICATION_CHILD_ORDER_CHANGED:
		update_configuration_warnings()
		_connect_grid_signals()

func _ready() -> void:
	update_configuration_warnings()
	_connect_grid_signals()

	if Engine.is_editor_hint():
		return

	if inventory and is_instance_valid(inventory):
		if "inventory_changed" in inventory:
			if not inventory.inventory_changed.is_connected(_update_grid):
				inventory.inventory_changed.connect(_update_grid)

	_setup_grid()

func _connect_grid_signals() -> void:
	var grid = get_grid_container()
	if grid:
		if not grid.minimum_size_changed.is_connected(_on_grid_min_size_changed):
			grid.minimum_size_changed.connect(_on_grid_min_size_changed)
		_on_grid_min_size_changed()

func _on_grid_min_size_changed() -> void:
	var grid = get_grid_container()
	if grid:
		custom_minimum_size = grid.get_combined_minimum_size()

func _setup_grid() -> void:
	var grid = get_grid_container()
	if grid == null:
		return

	for child in grid.get_children():
		child.queue_free()

	if inventory == null or not is_instance_valid(inventory):
		_on_grid_min_size_changed()
		return

	for i in range(inventory.slots.size()):
		var slot_instance: Node
		if slot_scene:
			slot_instance = slot_scene.instantiate()
		else:
			slot_instance = ItemSlotNode.new()
			slot_instance.custom_minimum_size = Vector2(48, 48)

		grid.add_child(slot_instance)

		if slot_instance.has_method("set_slot_index"):
			slot_instance.set_slot_index(i)
		elif "slot_index" in slot_instance:
			slot_instance.slot_index = i

		if slot_instance.has_method("display_item"):
			var amt = inventory.amounts[i] if i < inventory.amounts.size() else 0
			slot_instance.display_item(inventory.slots[i], amt)

		if slot_instance.has_signal("item_swapped"):
			slot_instance.item_swapped.connect(_on_slot_swapped)

	_on_grid_min_size_changed()

func _update_grid() -> void:
	var grid = get_grid_container()
	if grid == null:
		return

	if inventory == null or not is_instance_valid(inventory):
		for child in grid.get_children():
			child.queue_free()
		_on_grid_min_size_changed()
		return

	var children = grid.get_children()
	if children.size() != inventory.slots.size():
		_setup_grid()
		return

	for i in range(inventory.slots.size()):
		var slot = children[i]
		if slot.has_method("display_item"):
			var amt = inventory.amounts[i] if i < inventory.amounts.size() else 0
			slot.display_item(inventory.slots[i], amt)

func _on_slot_swapped(from_idx: int, to_idx: int) -> void:
	if inventory and is_instance_valid(inventory):
		inventory.swap_or_merge_slots(from_idx, to_idx)
