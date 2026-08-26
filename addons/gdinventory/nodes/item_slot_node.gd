class_name ItemSlotNode
extends PanelContainer

signal item_swapped(from_index: int, to_index: int)

@export var slot_index: int = 0

var icon_rect: TextureRect
var amount_label: Label

var current_item: ItemResource = null
var current_amount: int = 0

func _ensure_sub_nodes_exist() -> void:
	if not icon_rect:
		if has_node("ItemIcon"):
			icon_rect = $ItemIcon
		else:
			icon_rect = TextureRect.new()
			icon_rect.name = "ItemIcon"
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
			add_child(icon_rect)

	if not amount_label:
		if has_node("AmountLabel"):
			amount_label = $AmountLabel
		else:
			amount_label = Label.new()
			amount_label.name = "AmountLabel"
			amount_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			amount_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			amount_label.set_anchors_preset(Control.PRESET_FULL_RECT)
			add_child(amount_label)

func display_item(item: ItemResource, amount: int) -> void:
	current_item = item
	current_amount = amount

	_ensure_sub_nodes_exist()

	if current_item and current_item.icon:
		icon_rect.texture = current_item.icon
		icon_rect.visible = true
		if amount > 1:
			amount_label.text = str(amount)
			amount_label.visible = true
		else:
			amount_label.visible = false
	else:
		icon_rect.texture = null
		icon_rect.visible = false
		amount_label.visible = false

# Drag and Drop
func _get_drag_data(_at_position: Vector2) -> Variant:
	if current_item == null:
		return null

	var drag_data = {
		"from_slot_index": slot_index,
		"item": current_item,
		"amount": current_amount
	}

	var preview_texture = TextureRect.new()
	preview_texture.texture = current_item.icon
	preview_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_texture.custom_minimum_size = Vector2(40, 40)

	var preview_control = Control.new()
	preview_control.add_child(preview_texture)
	preview_texture.position = -Vector2(20, 20)
	set_drag_preview(preview_control)

	return drag_data

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("from_slot_index")

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var from_idx = data["from_slot_index"]
	if from_idx != slot_index:
		item_swapped.emit(from_idx, slot_index)
