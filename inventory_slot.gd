extends Control
class_name InventorySlot

var item_type: Global.ItemType = Global.ItemType.EMPTY

@onready var item_icon: TextureRect = $ItemIcon
@onready var label: Label = $Label

func _ready() -> void:
	if item_icon: item_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if label: label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	display_item(item_type)

func display_item(new_type: Global.ItemType) -> void:
	item_type = new_type
	if item_type == Global.ItemType.EMPTY:
		item_icon.texture = null
		label.text = "EMPTY"
	else:
		item_icon.texture = load("res://icon.svg") #заглушка
		label.text = Global.ItemType.keys()[item_type]

func _get_drag_data(_at_position: Vector2) -> Variant:
	if item_type == Global.ItemType.EMPTY and label.text == "EMPTY":
		return null
		
	var drag_data: Dictionary = {
		"source_slot": self,
		"item_type": item_type if item_type != Global.ItemType.EMPTY else Global.ItemType.WATER_VIAL
	}	
	
	var preview_texture: TextureRect = TextureRect.new()
	preview_texture.texture = item_icon.texture if item_icon.texture else load("res://icon.svg")
	preview_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_texture.size = size
	preview_texture.position = -size / 2
	
	var preview_control: Control = Control.new()
	preview_control.add_child(preview_texture)
	set_drag_preview(preview_control)
	
	return drag_data


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	# Ячейка примет данные, если это словарь с типом предмета
	return data is Dictionary and data.has("item_type")

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var source_slot = data["source_slot"]
	var moved_item_type: Global.ItemType = data["item_type"]
	
	if source_slot.name == "VialSlot" or source_slot.label.text in ["HEAL_POTION", "ANTIDOTE", "TRASH_SLURRY"]:
		var final_type = Global.ItemType.EMPTY
		if source_slot.label.text == "HEAL_POTION": final_type = Global.ItemType.WATER_VIAL # или тип зелья, если добавить в Enum
		if source_slot.label.text == "ANTIDOTE": final_type = Global.ItemType.WATER_VIAL
		
		self.display_item(final_type)
		# Если в Enum появятся типы зелий, можно переписать под них. 
		# Пока оставлю визуальное имя для теста:
		self.label.text = source_slot.label.text
		
		source_slot.display_item(Global.ItemType.EMPTY)
		source_slot.label.text = "EMPTY"
	else:
		var temp_type: Global.ItemType = self.item_type
		var temp_text: String = self.label.text
		
		self.display_item(moved_item_type)
		source_slot.display_item(temp_type)
		source_slot.label.text = temp_text
	
	if Global.ui_manager:
		Global.ui_manager._update_data_from_ui()
