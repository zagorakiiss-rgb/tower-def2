extends Node
class_name TowerManager

signal tower_updated
signal item_added(item, slot)
signal item_removed(item, slot)
signal items_fused(triple_item, slot)

const MAX_SLOTS = 7

var slots: Array = []  # Array of ItemInstance
var current_gold: int = 10
var current_level: int = 1
var shop_tier: int = 1

func _init():
	# CORRECTION: Initialiser slots immédiatement dans _init, pas seulement dans _ready
	slots.resize(MAX_SLOTS)
	for i in range(MAX_SLOTS):
		slots[i] = null

func _ready():
	# Double vérification au cas où _init n'aurait pas été appelé
	if slots.size() == 0:
		slots.resize(MAX_SLOTS)
		for i in range(MAX_SLOTS):
			slots[i] = null

func can_add_item(item_data: ItemData, slot_index: int) -> bool:
	# VÉRIFICATION: S'assurer que slots est initialisé
	if slots == null or slots.size() == 0:
		push_error("TowerManager: slots n'est pas initialisé!")
		return false
	
	if slot_index < 0 or slot_index >= slots.size():
		return false
	if item_data == null:
		return false
	return slots[slot_index] == null

func add_item(item_data: ItemData, slot_index: int) -> bool:
	if not can_add_item(item_data, slot_index):
		return false
	
	var instance = ItemInstance.new(item_data)
	slots[slot_index] = instance
	
	emit_signal("item_added", instance, slot_index)
	emit_signal("tower_updated")
	
	# Vérifier les fusions triples
	_check_for_fusions()
	
	return true

func remove_item(slot_index: int) -> ItemData:
	# VÉRIFICATION: S'assurer que slots est initialisé
	if slots == null or slots.size() == 0:
		return null
	
	if slot_index < 0 or slot_index >= slots.size():
		return null
	
	var instance = slots[slot_index]
	if instance == null:
		return null
	
	slots[slot_index] = null
	emit_signal("item_removed", instance, slot_index)
	emit_signal("tower_updated")
	return instance.item_data

func move_item(from_slot: int, to_slot: int) -> bool:
	if slots == null or slots.size() == 0:
		return false
	
	if from_slot == to_slot:
		return false
	
	if from_slot < 0 or from_slot >= slots.size():
		return false
	if to_slot < 0 or to_slot >= slots.size():
		return false
	
	if slots[from_slot] == null:
		return false
	
	# Échanger ou déplacer
	var temp = slots[to_slot]
	slots[to_slot] = slots[from_slot]
	slots[from_slot] = temp
	
	emit_signal("tower_updated")
	return true

func _check_for_fusions():
	# Vérifier chaque ID pour des triples
	var id_positions: Dictionary = {}
	
	for i in range(slots.size()):
		if slots[i] != null and slots[i].item_data != null:
			var item_id = slots[i].item_data.id
			if not id_positions.has(item_id):
				id_positions[item_id] = []
			id_positions[item_id].append(i)
	
	# Fusionner les triples
	for item_id in id_positions.keys():
		var positions = id_positions[item_id]
		while positions.size() >= 3:
			# VÉRIFICATION: S'assurer qu'on a bien 3 positions
			if positions.size() < 3:
				break
			
			# Prendre les 3 premiers slots
			var fuse_slots = [positions[0], positions[1], positions[2]]
			_fuse_items(fuse_slots, item_id)
			
			# Retirer les 3 premières positions
			positions.remove_at(0)
			positions.remove_at(0)
			positions.remove_at(0)

func _fuse_items(fuse_slots: Array, base_item_id: String):
	# VÉRIFICATIONS: S'assurer que tous les slots sont valides
	if fuse_slots.size() < 3:
		return
	
	for slot_idx in fuse_slots:
		if slot_idx < 0 or slot_idx >= slots.size():
			return
		if slots[slot_idx] == null or slots[slot_idx].item_data == null:
			return
	
	# Créer l'item amélioré
	var base_item = slots[fuse_slots[0]].item_data
	
	# Vider les 3 slots
	for slot in fuse_slots:
		slots[slot] = null
	
	# Créer la version améliorée
	var upgraded = ItemInstance.new(base_item)
	upgraded.is_triple = true
	upgraded.bonus_stats = base_item.base_stats.duplicate()
	for key in upgraded.bonus_stats.keys():
		upgraded.bonus_stats[key] *= 2  # Double les stats
	
	# Mettre dans le premier slot
	slots[fuse_slots[0]] = upgraded
	
	emit_signal("items_fused", upgraded, fuse_slots[0])
	emit_signal("tower_updated")

func calculate_total_stats() -> Dictionary:
	var total = {"damage": 0, "health": 0, "defense": 0, "speed": 0}
	
	for slot in slots:
		if slot != null and slot is ItemInstance:
			var stats = slot.get_total_stats()
			for key in total.keys():
				if stats.has(key):
					total[key] += stats[key]
	
	return total

func get_active_synergies() -> Dictionary:
	var tag_counts: Dictionary = {}
	
	for slot in slots:
		if slot != null and slot.item_data != null:
			# Correction: Itérer sur PackedStringArray avec vérification
			var tags = slot.item_data.synergy_tags
			if tags != null:
				for i in range(tags.size()):
					var tag = tags[i]
					if not tag_counts.has(tag):
						tag_counts[tag] = 0
					tag_counts[tag] += 1
	
	# Calculer les synergies actives (2+ items du même tag)
	var synergies = {}
	for tag in tag_counts.keys():
		if tag_counts[tag] >= 2:
			synergies[tag] = tag_counts[tag]
	
	return synergies

func clear():
	for i in range(slots.size()):
		if i < slots.size():
			slots[i] = null
	emit_signal("tower_updated")

class ItemInstance:
	var item_data: ItemData
	var is_triple: bool = false
	var bonus_stats: Dictionary = {}
	
	func _init(data: ItemData):
		if data == null:
			push_error("ItemInstance créé avec data null!")
			return
		item_data = data
	
	func get_total_stats() -> Dictionary:
		if item_data == null:
			return {"damage": 0, "health": 0, "defense": 0, "speed": 0}
		
		var total = item_data.base_stats.duplicate()
		if is_triple:
			for key in bonus_stats.keys():
				if total.has(key):
					total[key] += bonus_stats[key]
		return total
	
	func get_display_stats() -> String:
		var stats = get_total_stats()
		var text = ""
		for key in stats.keys():
			if stats[key] != 0:
				text += key.capitalize() + ": " + str(stats[key]) + "\n"
		return text.strip_edges()
