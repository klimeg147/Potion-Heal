extends CanvasLayer

var cauldron_ingredients: Array = []

@onready var base_layout: Control = $BaseLayout
@onready var hotbar_grid: GridContainer = $BaseLayout/InventoryManager/HotbarGrid
@onready var main_inventory_grid: GridContainer = $BaseLayout/InventoryManager/MainInventoryGrid
@onready var cauldron_button: TextureButton = $BaseLayout/Cauldron
@onready var vial_slot: InventorySlot = $BaseLayout/VialSlot
@onready var craft_button: Button = $BaseLayout/CraftButton

func _ready() -> void:
	Global.ui_manager = self
	cauldron_ingredients.clear()
	base_layout.visible = true
	
	main_inventory_grid.visible = false
	if cauldron_button: cauldron_button.visible = false
	if vial_slot: vial_slot.visible = false
	if craft_button: craft_button.visible = false
	if cauldron_button: cauldron_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	SignalManager.workbench_changed.connect(_update_data_from_ui)
	_generate_full_inventory()
	
	if craft_button: craft_button.pressed.connect(start_cauldron_craft)

func toggle_backpack() -> void:
	main_inventory_grid.visible = !main_inventory_grid.visible

func toggle_workbench_craft() -> void:
	var target_visibility = !main_inventory_grid.visible
	main_inventory_grid.visible = target_visibility
	if cauldron_button: cauldron_button.visible = target_visibility
	if vial_slot: vial_slot.visible = target_visibility
	if craft_button: craft_button.visible = target_visibility

func start_cauldron_craft() -> void:
	if vial_slot.item_type != Global.ItemType.WATER_VIAL:
		print("Ошибка: Нет колбы с водой!")
		return
	var craft_result = Global.check_cauldron_recipe(cauldron_ingredients)
	if craft_result == Global.PotionResult.HEALING_POTION:
		vial_slot.label.text = "HEAL_POTION"
	elif craft_result == Global.PotionResult.ANTIDOTE:
		vial_slot.label.text = "ANTIDOTE"
	else:
		vial_slot.label.text = "TRASH_SLURRY"
		
	vial_slot.item_type = Global.ItemType.EMPTY
	vial_slot.item_icon.texture = load("res://icon.svg")
	cauldron_ingredients.clear()
	_update_data_from_ui()

func _update_data_from_ui() -> void:
	for i in range(24): Global.inventory_slots[i] = Global.ItemType.EMPTY
	var idx = 0
	for slot in hotbar_grid.get_children():
		if slot is InventorySlot: Global.inventory_slots[idx] = slot.item_type; idx += 1
	for slot in main_inventory_grid.get_children():
		if slot is InventorySlot: Global.inventory_slots[idx] = slot.item_type; idx += 1

func _generate_full_inventory() -> void:
	for child in hotbar_grid.get_children(): child.queue_free()
	for child in main_inventory_grid.get_children(): child.queue_free()
	var slot_scene = load("res://inventory_slot.tscn")
	for i in range(24):
		var new_slot = slot_scene.instantiate() as InventorySlot
		if i < 8: hotbar_grid.add_child(new_slot)
		else: main_inventory_grid.add_child(new_slot)
		new_slot.display_item(Global.inventory_slots[i])
