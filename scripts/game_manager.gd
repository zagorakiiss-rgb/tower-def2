extends Node
class_name GameManager

enum GameState {
	MAIN_MENU,
	SHOP_PHASE,
	BATTLE_PHASE,
	RESULTS
}

signal state_changed(new_state)
signal round_started(round_number)
signal game_over(final_score)

var current_state: GameState = GameState.MAIN_MENU
var current_round: int = 1
var wins: int = 0
var losses: int = 0

var tower_manager: TowerManager
var shop_manager: ShopManager
var battle_simulator: BattleSimulator
var item_database: Node  # Instance locale, pas d'autoload

func _ready():
	# Créer l'item database en premier (requis par les autres systèmes)
	item_database = load("res://scripts/item_database.gd").new()
	add_child(item_database)
	
	tower_manager = TowerManager.new()
	add_child(tower_manager)
	
	shop_manager = ShopManager.new()
	add_child(shop_manager)
	shop_manager.initialize(tower_manager, item_database)
	
	battle_simulator = BattleSimulator.new()
	add_child(battle_simulator)
	
	# Connecter le signal de fin de combat
	battle_simulator.battle_completed.connect(_on_battle_completed)

func start_new_game():
	current_round = 1
	wins = 0
	losses = 0
	tower_manager.clear()
	tower_manager.current_gold = 10
	tower_manager.current_level = 1
	tower_manager.shop_tier = 1
	
	change_state(GameState.SHOP_PHASE)
	start_shop_phase()

func start_shop_phase():
	emit_signal("round_started", current_round)
	shop_manager.start_new_round()
	change_state(GameState.SHOP_PHASE)

func end_shop_phase():
	change_state(GameState.BATTLE_PHASE)
	start_battle()

func start_battle():
	# Créer une tour ennemie aléatoire pour le test
	var enemy_tower = _generate_enemy_tower()
	
	# VÉRIFICATION: Si la tour ennemie est vide, créer une tour par défaut
	if enemy_tower == null:
		push_warning("Tour ennemie null, création d'une tour par défaut")
		enemy_tower = TowerManager.new()
		# Ajouter au moins un item par défaut
		var default_items = item_database.get_random_items(1, 0)
		if default_items.size() > 0:
			enemy_tower.add_item(default_items[0], 0)
	
	# CORRECTION: Utiliser la nouvelle méthode avec délais
	battle_simulator.start_battle_simulation(tower_manager, enemy_tower)

func _on_battle_completed(result: Dictionary):
    """Appelé quand le combat est terminé"""
	# Gérer le résultat
	if result.winner == "player":
		wins += 1
	elif result.winner == "opponent":
		losses += 1
	
	# Vérifier fin de partie
	if losses >= 3:
		end_game()
	else:
		current_round += 1
		# Retour à la boutique après un délai
		get_tree().create_timer(3.0).timeout.connect(start_shop_phase)

func _generate_enemy_tower() -> TowerManager:
	var enemy = TowerManager.new()
	
	# VÉRIFICATION: S'assurer que item_database est valide
	if item_database == null:
		push_error("ItemDatabase est null!")
		return enemy
	
	# CORRECTION: Utiliser float() pour éviter la division entière, puis convertir en int
	var item_count = int(min(3.0 + float(current_round) / 2.0, 7.0))
	var max_rarity = int(min(float(current_round) / 3.0, 4.0))
	
	# VÉRIFICATION: Obtenir les items avec vérification
	var items = item_database.get_random_items(item_count, max_rarity)
	
	# VÉRIFICATION: Si aucun item n'est retourné, essayer avec une rareté plus basse
	if items == null or items.size() == 0:
		push_warning("Aucun item trouvé avec max_rarity=" + str(max_rarity) + ", essai avec rareté 0")
		items = item_database.get_random_items(item_count, 0)
	
	# VÉRIFICATION: Si toujours vide, retourner la tour vide
	if items == null or items.size() == 0:
		push_error("Impossible de générer des items pour l'ennemi!")
		return enemy
	
	# Ajouter les items à la tour ennemie
	for i in range(min(items.size(), 7)):  # Max 7 slots
		if items[i] != null:
			enemy.add_item(items[i], i)
	
	return enemy

func end_game():
	change_state(GameState.RESULTS)
	emit_signal("game_over", wins * 100 - losses * 50)

func change_state(new_state: GameState):
	current_state = new_state
	emit_signal("state_changed", new_state)

func get_state_name() -> String:
	match current_state:
		GameManager.GameState.MAIN_MENU: return "Main Menu"
		GameManager.GameState.SHOP_PHASE: return "Shop Phase"
		GameManager.GameState.BATTLE_PHASE: return "Battle Phase"
		GameManager.GameState.RESULTS: return "Results"
	return "Unknown"
