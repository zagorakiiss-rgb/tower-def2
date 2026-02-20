extends Panel

@onready var stats_label = $StatsPanel/StatsLabel
@onready var synergies_label = $SynergiesLabel
@onready var slots_container = $SlotsContainer

var tower_manager: TowerManager
var slot_buttons: Array = []
var selected_slot: int = -1  # Slot actuellement sélectionné pour la vente
var sell_button: Button = null  # Bouton de vente

func _ready():
	# Collecter les boutons de slot
	for i in range(slots_container.get_child_count()):
		var btn = slots_container.get_child(i)
		slot_buttons.append(btn)
		btn.pressed.connect(func(): _on_slot_clicked(i))
	
	# Créer le bouton de vente
	_create_sell_button()
	
	selected_slot = -1

func _create_sell_button():
    """Crée un bouton de vente visible sous les slots"""
	sell_button = Button.new()
	sell_button.text = "💰 VENDRE (0 or)"
	sell_button.custom_minimum_size = Vector2(300, 40)
	sell_button.disabled = true  # Désactivé par défaut (aucun item sélectionné)
	sell_button.pressed.connect(_on_sell_button_pressed)
	
	# Style du bouton
	sell_button.modulate = Color(1, 0.8, 0.2)  # Jaune/or
	
	# Ajouter à la fin du slots_container
	slots_container.add_child(sell_button)
	
	# Espacement
	slots_container.add_spacer(false)

func initialize(manager: TowerManager):
	tower_manager = manager
	tower_manager.tower_updated.connect(update_display)
	update_display()

func update_display():
	if tower_manager == null:
		return
	
	# Mettre à jour les stats
	var stats = tower_manager.calculate_total_stats()
	var stats_text = "📊 Stats Totales:\n"
	stats_text += "⚔ Dégâts: " + str(stats.damage) + "\n"
	stats_text += "❤ Santé: " + str(stats.health) + "\n"
	stats_text += "🛡 Défense: " + str(stats.defense) + "\n"
	stats_text += "⚡ Vitesse: " + str(stats.speed)
	stats_label.text = stats_text
	
	# Mettre à jour les synergies
	var synergies = tower_manager.get_active_synergies()
	if synergies.size() > 0:
		var syn_text = "🔗 Synergies: "
		for tag in synergies.keys():
			syn_text += tag + "(" + str(synergies[tag]) + ") "
		synergies_label.text = syn_text
	else:
		synergies_label.text = "🔗 Aucune synergie active"
	
	# Mettre à jour les slots
	for i in range(tower_manager.slots.size()):
		var btn = slot_buttons[i]
		var item = tower_manager.slots[i]
		
		if item != null:
			var display_name = item.item_data.name
			if item.is_triple:
				display_name = "⭐ " + display_name
			
			btn.text = display_name
			
			# Icône
			if ResourceLoader.exists(item.item_data.texture_path):
				btn.icon = load(item.item_data.texture_path)
				btn.expand_icon = true
			
			# Tooltip détaillé
			var tooltip = item.item_data.description + "\n"
			tooltip += item.get_display_stats()
			
			# Ajouter les tags
			if item.item_data.synergy_tags.size() > 0:
				var tags_str = ""
				for j in range(item.item_data.synergy_tags.size()):
					if j > 0:
						tags_str += ", "
					tags_str += item.item_data.synergy_tags[j]
				tooltip += "\nTags: " + tags_str
			
			# Ajouter info de vente
			var sell_price = _get_sell_price(item.item_data)
			tooltip += "\n\n💰 Clic droit ou bouton VENDRE pour " + str(sell_price) + " or"
			
			if item.is_triple:
				tooltip += "\n✨ Item Triple (stats doublées)"
			btn.tooltip_text = tooltip
			
			# Couleur selon rareté (sauf si sélectionné)
			if selected_slot != i:
				var colors = [Color.WHITE, Color.GREEN, Color.BLUE, Color.PURPLE, Color.GOLD]
				if item.item_data.rarity >= 0 and item.item_data.rarity < colors.size():
					btn.modulate = colors[item.item_data.rarity]
			else:
				# Slot sélectionné - highlight jaune vif
				btn.modulate = Color(1, 1, 0)  # Jaune pur
		else:
			btn.text = "Emplacement " + str(i + 1)
			btn.icon = null
			btn.tooltip_text = ""
			btn.modulate = Color.WHITE
			
			# Si slot vide et sélectionné, désélectionner
			if selected_slot == i:
				selected_slot = -1
	
	# Mettre à jour le bouton de vente
	_update_sell_button()

func _update_sell_button():
    """Met à jour l'état du bouton de vente"""
	if sell_button == null:
		return
	
	if selected_slot >= 0 and selected_slot < tower_manager.slots.size():
		var item = tower_manager.slots[selected_slot]
		if item != null:
			var price = _get_sell_price(item.item_data)
			sell_button.text = "💰 VENDRE (" + str(price) + " or)"
			sell_button.disabled = false
			sell_button.modulate = Color(1, 0.8, 0.2)  # Jaune/or actif
		else:
			sell_button.text = "💰 VENDRE (0 or)"
			sell_button.disabled = true
			sell_button.modulate = Color(0.5, 0.5, 0.5)  # Gris inactif
	else:
		sell_button.text = "💰 VENDRE (sélectionnez un item)"
		sell_button.disabled = true
		sell_button.modulate = Color(0.5, 0.5, 0.5)  # Gris inactif

func _get_sell_price(item_data: ItemData) -> int:
	if item_data == null:
		return 0
	var base_cost = [3, 5, 7, 9, 12]
	var price = 0
	if item_data.rarity >= 0 and item_data.rarity < base_cost.size():
		price = base_cost[item_data.rarity]
	return int(price / 2.0)

func _on_slot_clicked(slot_index: int):
	var game_main = get_parent()
	if game_main == null or game_main.game_manager == null:
		return
	
	# Vérifier si un item existe dans ce slot
	if slot_index < 0 or slot_index >= tower_manager.slots.size():
		return
	
	var item = tower_manager.slots[slot_index]
	
	if item == null:
		# Slot vide - désélectionner
		selected_slot = -1
		update_display()
		return
	
	# Clic gauche : sélectionner pour vente
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		# Toggle sélection
		if selected_slot == slot_index:
			selected_slot = -1  # Désélectionner
		else:
			selected_slot = slot_index  # Sélectionner
		update_display()
		return
	
	# Clic droit : vendre immédiatement
	_sell_item(slot_index)

func _on_sell_button_pressed():
    """Appelé quand le bouton VENDRE est pressé"""
	if selected_slot >= 0:
		_sell_item(selected_slot)

func _sell_item(slot_index: int):
	var game_main = get_parent()
	if game_main == null or game_main.game_manager == null:
		return
	
	var gm = game_main.game_manager
	
	# Vérifier si un item existe
	if slot_index < 0 or slot_index >= tower_manager.slots.size():
		return
	
	var item = tower_manager.slots[slot_index]
	if item == null:
		return
	
	# Calculer le prix de vente
	var sell_price = _get_sell_price(item.item_data)
	var item_name = item.item_data.name
	
	# Vendre
	if gm.shop_manager.sell_item(slot_index):
		print("💰 " + item_name + " vendu pour " + str(sell_price) + " or!")
		
		# Désélectionner après vente
		selected_slot = -1
		
		# Mettre à jour l'affichage
		update_display()
		
		# Mettre à jour aussi l'UI de la boutique si visible
		var shop_ui = game_main.get_node_or_null("ShopUI")
		if shop_ui and shop_ui.has_method("update_gold_display"):
			shop_ui.update_gold_display()

func sell_selected_item():
    """Fonction publique pour vendre l'item sélectionné"""
	if selected_slot >= 0:
		_sell_item(selected_slot)
