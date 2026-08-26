@tool
extends EditorPlugin

func _enter_tree() -> void:
	add_custom_type(
		"InventoryGridNode",
		"GridContainer",
		preload("nodes/inventory_grid_node.gd"),
		preload("icon.svg") if ResourceLoader.exists("res://addons/gdinventory/icon.svg") else null
	)
	add_custom_type(
		"ItemSlotNode",
		"PanelContainer",
		preload("nodes/item_slot_node.gd"),
		null
	)
	add_custom_type(
		"InventoryDropZoneNode",
		"Control",
		preload("nodes/drop_zone_node.gd"),
		null
	)

func _exit_tree() -> void:
	remove_custom_type("InventoryGridNode")
	remove_custom_type("ItemSlotNode")
	remove_custom_type("InventoryDropZoneNode")
