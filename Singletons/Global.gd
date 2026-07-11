extends Node

enum ItemType { EMPTY, RED_FLOWER, GREEN_HERB, WATER_VIAL, COAL }
enum PotionResult { NONE, HEALING_POTION, ANTIDOTE, TRASH }

const RECIPES: Dictionary = {
	"healing_potion": [ItemType.RED_FLOWER, ItemType.RED_FLOWER, ItemType.COAL],
	"antidote": [ItemType.GREEN_HERB, ItemType.GREEN_HERB]
}

var current_day: int = 1
var player_gold: int = 100
var inventory_slots: Array[Global.ItemType] = []
var next_spawn_point: String = ""

var ui_manager: CanvasLayer = null

func _ready() -> void:
	_init_start_inventory()
	load_today_quests()
	
func _init_start_inventory() -> void:
	inventory_slots.resize(24)
	inventory_slots.fill(ItemType.EMPTY)
	
	# Наполнение тестовыми предметами
	inventory_slots[0] = ItemType.RED_FLOWER
	inventory_slots[1] = ItemType.RED_FLOWER
	inventory_slots[2] = ItemType.GREEN_HERB
	inventory_slots[3] = ItemType.WATER_VIAL
	inventory_slots[4] = ItemType.WATER_VIAL
	inventory_slots[5] = ItemType.COAL

func check_cauldron_recipe(cauldron_list: Array) -> PotionResult:
	for potion_id in RECIPES:
		var recipe_sequence: Array = RECIPES[potion_id]
		if cauldron_list.size() != recipe_sequence.size():
			continue
		var is_match: bool = true
		for i in range(cauldron_list.size()):
			if cauldron_list[i] != recipe_sequence[i]:
				is_match = false
				break
		if is_match:
			if potion_id == "healing_potion": return PotionResult.HEALING_POTION
			if potion_id == "antidote": return PotionResult.ANTIDOTE
	return PotionResult.TRASH

class AlchemyQuest:
	var npc_name: String
	var dialog_text: String
	var required_potion: String
	var reward_gold: int
	func _init(p_name: String, p_text: String, p_potion: String, p_reward: int) -> void:
		self.npc_name = p_name
		self.dialog_text = p_text
		self.required_potion = p_potion
		self.reward_gold = p_reward

const DAILY_QUESTS: Dictionary = {
	1: [
		[ "Крестьянин", "Ох, мастер, спину прихватило... Сварите что-нибудь согревающее.", "healing_potion", 20 ],
		[ "Стражник", "Меня цапнула змея. Нужен антидот, срочно!", "antidote", 35 ]
	]
}

var today_quests_objects: Array = []

func load_today_quests() -> void:
	today_quests_objects.clear()
	if DAILY_QUESTS.has(current_day):
		var raw_quests_list: Array = DAILY_QUESTS[current_day]
		for data in raw_quests_list:
			var quest_obj = AlchemyQuest.new(data[0], data[1], data[2], data[3])
			today_quests_objects.append(quest_obj)

func advance_to_next_day() -> void:
	current_day += 1
	load_today_quests()
