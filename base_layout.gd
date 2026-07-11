extends Control

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("item_type")

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var source_slot: InventorySlot = data["source_slot"]
	var added_item: Global.ItemType = data["item_type"]
	
	if added_item == Global.ItemType.EMPTY or source_slot == owner.vial_slot:
		return
		
	#owner — это корень сцены (GameUI), дописать ингредиент в его массив
	owner.cauldron_ingredients.append(added_item)
	source_slot.display_item(Global.ItemType.EMPTY)
	
	# Вывод в консоль для проверки
	var text_steps: Array = []
	for item in owner.cauldron_ingredients:
		text_steps.append(Global.ItemType.keys()[item])
	print("Компонент добавлен в чан! Содержимое котла: ", text_steps)
	
	# Обновляем инвентарь через корень
	owner._update_data_from_ui()
