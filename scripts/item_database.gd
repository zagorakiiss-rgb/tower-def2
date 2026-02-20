extends Node

var items: Dictionary = {}

func _ready():
	_init_items()

func _init_items():
	# Épées
	_add_item("sword_iron", "Épée de Fer", "Une épée basique mais fiable.", 
			  0, {"damage": 10, "health": 0}, PackedStringArray(["weapon", "melee", "iron"]), "res://assets/sprites/items/sword_iron.png")
	
	_add_item("sword_fire", "Épée de Feu", "Brûle les ennemis.", 
			  2, {"damage": 15, "health": 0}, PackedStringArray(["weapon", "melee", "fire", "magic"]), "res://assets/sprites/items/sword_fire.png")
	
	_add_item("sword_ice", "Épée de Glace", "Gèle les ennemis sur place.", 
			  2, {"damage": 12, "health": 0}, PackedStringArray(["weapon", "melee", "ice", "magic"]), "res://assets/sprites/items/sword_ice.png")
	
	# Boucliers
	_add_item("shield_wood", "Bouclier en Bois", "Protection basique.", 
			  0, {"damage": 0, "health": 20, "defense": 5}, PackedStringArray(["armor", "shield", "wood"]), "res://assets/sprites/items/shield_wood.png")
	
	_add_item("shield_steel", "Bouclier d'Acier", "Protection renforcée.", 
			  1, {"damage": 0, "health": 35, "defense": 10}, PackedStringArray(["armor", "shield", "steel"]), "res://assets/sprites/items/shield_steel.png")
	
	_add_item("shield_magic", "Bouclier Magique", "Protège contre la magie.", 
			  3, {"damage": 0, "health": 30, "defense": 8}, PackedStringArray(["armor", "shield", "magic"]), "res://assets/sprites/items/shield_magic.png")
	
	# Potions
	_add_item("potion_health", "Potion de Soin", "Restaure 20 PV.", 
			  0, {"damage": 0, "health": 20}, PackedStringArray(["consumable", "healing"]), "res://assets/sprites/items/potion_health.png")
	
	_add_item("potion_mana", "Potion de Mana", "Restaure 20 PM.", 
			  0, {"damage": 5, "health": 0}, PackedStringArray(["consumable", "magic"]), "res://assets/sprites/items/potion_mana.png")
	
	# Arcs
	_add_item("bow_wood", "Arc en Bois", "Portée moyenne.", 
			  0, {"damage": 8, "health": 0, "speed": 2}, PackedStringArray(["weapon", "ranged", "wood"]), "res://assets/sprites/items/bow_wood.png")
	
	_add_item("bow_elven", "Arc Elfique", "Rapide et précis.", 
			  2, {"damage": 12, "health": 0, "speed": 5}, PackedStringArray(["weapon", "ranged", "wood", "magic"]), "res://assets/sprites/items/bow_elven.png")
	
	# Bâtons
	_add_item("staff_arcane", "Bâton Arcanique", "Puissance magique brute.", 
			  2, {"damage": 15, "health": 10}, PackedStringArray(["weapon", "magic", "staff"]), "res://assets/sprites/items/staff_arcane.png")
	
	_add_item("staff_nature", "Bâton de la Nature", "Canalise la vie.", 
			  2, {"damage": 10, "health": 20}, PackedStringArray(["weapon", "magic", "staff", "nature"]), "res://assets/sprites/items/staff_nature.png")
	
	# Armures
	_add_item("armor_leather", "Armure de Cuir", "Légère et flexible.", 
			  0, {"damage": 0, "health": 15, "defense": 3}, PackedStringArray(["armor", "body"]), "res://assets/sprites/items/armor_leather.png")
	
	_add_item("armor_plate", "Armure de Plaque", "Protection lourde.", 
			  1, {"damage": 0, "health": 40, "defense": 15}, PackedStringArray(["armor", "body"]), "res://assets/sprites/items/armor_plate.png")
	
	_add_item("armor_dragon", "Armure de Dragon", "Forgée dans le feu.", 
			  4, {"damage": 5, "health": 60, "defense": 20}, PackedStringArray(["armor", "body", "fire", "legendary"]), "res://assets/sprites/items/armor_dragon.png")
	
	# Anneaux
	_add_item("ring_gold", "Anneau d'Or", "Augmente la chance.", 
			  1, {"damage": 2, "health": 5, "speed": 2}, PackedStringArray(["accessory", "ring"]), "res://assets/sprites/items/ring_gold.png")
	
	_add_item("ring_silver", "Anneau d'Argent", "Protection magique.", 
			  1, {"damage": 0, "health": 10, "defense": 5}, PackedStringArray(["accessory", "ring", "magic"]), "res://assets/sprites/items/ring_silver.png")

# CORRECTION: Renommer 'name' en 'item_name' pour éviter le shadowing de Node.name
func _add_item(id: String, item_name: String, desc: String, rarity: int, stats: Dictionary, tags: PackedStringArray, texture: String):
	var item = ItemData.new()
	if item == null:
		push_error("Impossible de créer ItemData!")
		return
	
	item.id = id
	item.name = item_name  # Utiliser item_name au lieu de name
	item.description = desc
	item.rarity = rarity
	item.base_stats = stats
	item.synergy_tags = tags
	item.texture_path = texture
	items[id] = item

func get_item(id: String) -> ItemData:
	if items.has(id):
		return items[id]
	return null

func get_random_items(count: int, max_rarity: int = 4) -> Array[ItemData]:
	var valid_items: Array[ItemData] = []
	
	# VÉRIFICATION: Si items est vide, retourner tableau vide
	if items == null or items.size() == 0:
		push_warning("ItemDatabase: Aucun item disponible!")
		return valid_items
	
	for item in items.values():
		if item != null and item.rarity <= max_rarity:
			valid_items.append(item)
	
	# VÉRIFICATION: Si pas assez d'items, retourner ce qu'on a
	if valid_items.size() == 0:
		return valid_items
	
	valid_items.shuffle()
	
	var result: Array[ItemData] = []
	var actual_count = min(count, valid_items.size())
	
	for i in range(actual_count):
		result.append(valid_items[i])
	
	return result
