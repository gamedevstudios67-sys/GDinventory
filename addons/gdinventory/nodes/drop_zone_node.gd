class_name InventoryDropZoneNode
extends Control

signal item_dropped_here(data: Dictionary)

@export var accept_any_item: bool = true

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if data is Dictionary and data.has("item"):
		return accept_any_item
	return false

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	item_dropped_here.emit(data)
