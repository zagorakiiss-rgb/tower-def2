extends Node
class_name ShopManager

signal shop_refreshed(items)
signal gold_changed(amount)
signal xp_changed(amount, level)

var available_items: Array[ItemData] = []
var frozen_items: Array[ItemData] = []
var tower_manager: TowerManager
var item_db: Node  # Référence à la base de données

var refresh_cost: int = 2
var xp_cost: int = 4

func _ready():
	pass

func initialize(tower: TowerManager, db: Node = null):
	tower_manager = tower
	item_db = db
	if item_db == null:
		# Fallback: créer une instance si pas fournie
		push_warning("ShopManager: ItemDatabase non fourni, création d'une instance")
		item_db = load("res://scripts/item_database.gd").new()
		add_child(item_db)
	
	# VÉRIFICATION: S'assurer que la boutique est initialisée avec des items
	refresh_shop(true)

func refresh_shop(free: bool = false) -> bool:
	if not free and tower_manager.current_gold < refresh_cost:
		return false
	
	if not free:
		tower_manager.current_gold -= refresh_cost
		emit_signal("gold_changed", tower_manager.current_gold)
	
	# Garder les items gelés
	available_items.clear()
	available_items.append_array(frozen_items)
	frozen_items.clear()
	
	# VÉRIFICATION: S'assurer que item_db est valide
	if item_db == null:
		push_error("ShopManager: ItemDatabase est null!")
		emit_signal("shop_refreshed", available_items)
		return false
	
	# Calculer combien d'items nouveaux on a besoin
	var needed_items = 5 - available_items.size()
	
	if needed_items > 0:
		# Ajouter de nouveaux items selon le niveau
		var new_items = item_db.get_random_items(needed_items, tower_manager.shop_tier)
		
		# VÉRIFICATION: Si get_random_items retourne null ou vide
		if new_items != null and new_items.size() > 0:
			available_items.append_array(new_items)
		else:
			push_warning("ShopManager: Aucun nouvel item disponible")
	
	emit_signal("shop_refreshed", available_items)
	return true

func freeze_item(item_index: int) -> bool:
	if item_index < 0 or item_index >= available_items.size():
		return false
	
	var item = available_items[item_index]
	if frozen_items.has(item):
		frozen_items.erase(item)
	else:
		frozen_items.append(item)
	
	return true

func buy_item(item_index: int, target_slot: int) -> bool:
	# VÉRIFICATION: Index valide
	if item_index < 0 or item_index >= available_items.size():
		push_error("ShopManager: Index d'achat invalide: " + str(item_index))
		return false
	
	var item = available_items[item_index]
	if item == null:
		push_error("ShopManager: Item à l'index " + str(item_index) + " est null")
		return false
	
	var cost = get_item_cost(item)
	
	if tower_manager.current_gold < cost:
		return false
	
	if not tower_manager.can_add_item(item, target_slot):
		return false
	
	# Acheter
	tower_manager.current_gold -= cost
	tower_manager.add_item(item, target_slot)
	
	# Retirer de la boutique
	available_items.remove_at(item_index)
	
	emit_signal("gold_changed", tower_manager.current_gold)
	emit_signal("shop_refreshed", available_items)
	
	return true

func sell_item(slot_index: int) -> bool:
	var item = tower_manager.remove_item(slot_index)
	if item == null:
		return false
	
	# CORRECTION: Utiliser float() pour éviter la division entière
	var sell_price = int(get_item_cost(item) / 2.0)
	tower_manager.current_gold += sell_price
	
	emit_signal("gold_changed", tower_manager.current_gold)
	return true

func buy_xp() -> bool:
	if tower_manager.current_gold < xp_cost:
		return false
	
	tower_manager.current_gold -= xp_cost
	tower_manager.current_level += 1
	
	# Augmenter le tier de boutique tous les 2 niveaux
	if tower_manager.current_level % 2 == 0 and tower_manager.shop_tier < 4:
		tower_manager.shop_tier += 1
	
	emit_signal("gold_changed", tower_manager.current_gold)
	emit_signal("xp_changed", tower_manager.current_level, tower_manager.shop_tier)
	return true

func get_item_cost(item: ItemData) -> int:
	if item == null:
		return 0
	var base_cost = [3, 5, 7, 9, 12]
	if item.rarity >= 0 and item.rarity < base_cost.size():
		return base_cost[item.rarity]
	return 0

func start_new_round(base_gold: int = 5):
	tower_manager.current_gold += base_gold + int(tower_manager.current_level * 1.0)
	emit_signal("gold_changed", tower_manager.current_gold)
	refresh_shop(true)
