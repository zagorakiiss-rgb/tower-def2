extends Node
class_name BattleSimulator

signal battle_started
signal turn_started(turn_number)
signal attack_made(attacker, defender, damage)
signal item_destroyed(item, slot)
signal battle_ended(winner, turns)
signal battle_completed(result)  # NOUVEAU: Signal pour la fin complète

class Combatant:
	var tower: TowerManager
	var is_player: bool
	var health: int = 0
	var max_health: int = 0
	var damage: int = 0
	var defense: int = 0
	var speed: int = 0
	var alive_items: Array = []  # slots avec items encore vivants
	
	func _init(t: TowerManager, player: bool):
		tower = t
		is_player = player
		_calculate_stats()
	
	func _calculate_stats():
		var stats = tower.calculate_total_stats()
		damage = stats.get("damage", 0)
		max_health = stats.get("health", 0)
		defense = stats.get("defense", 0)
		speed = stats.get("speed", 0)
		health = max_health
		
		# Initialiser les items vivants
		alive_items.clear()
		for i in range(tower.slots.size()):
			if tower.slots[i] != null:
				alive_items.append(i)
	
	func take_damage(amount: int) -> int:
		var actual_damage = max(1, amount - defense)
		health = max(0, health - actual_damage)
		return actual_damage
	
	func is_alive() -> bool:
		return health > 0

var player: Combatant
var opponent: Combatant
var current_turn: int = 0
var max_turns: int = 50
var battle_log: Array = []
var combat_speed: float = 1.0  # 1.0 = normal, 0.5 = lent, 2.0 = rapide
var _is_battling: bool = false  # Pour éviter les exécutions multiples

func set_combat_speed(speed: float):
    """Définir la vitesse du combat (0.5 = lent, 1.0 = normal, 2.0 = rapide)"""
	combat_speed = clamp(speed, 0.2, 3.0)

# CORRECTION: Fonction principale qui démarre le combat (pas de await ici)
func start_battle_simulation(player_tower: TowerManager, opponent_tower: TowerManager):
    """Démarre la simulation de combat avec des délais"""
	if _is_battling:
		push_warning("BattleSimulator: Combat déjà en cours!")
		return
	
	_is_battling = true
	
	# VÉRIFICATION: Tours valides
	if player_tower == null or opponent_tower == null:
		push_error("BattleSimulator: Une des tours est null!")
		_is_battling = false
		emit_signal("battle_completed", {"winner": "draw", "player_health": 0, "opponent_health": 0, "turns": 0, "log": []})
		return
	
	player = Combatant.new(player_tower, true)
	opponent = Combatant.new(opponent_tower, false)
	current_turn = 0
	battle_log.clear()
	
	emit_signal("battle_started")
	
	# Démarrer la séquence de combat avec des délais
	_combat_sequence()

# NOUVEAU: Séquence de combat avec des timers au lieu d'await
func _combat_sequence():
    """Séquence de combat avec des timers"""
	# Pause initiale
	_wait_then_call(0.5, _start_first_turn)

func _start_first_turn():
    """Démarre le premier tour"""
	# Déterminer qui commence (plus de speed = commence)
	var player_turn = player.speed >= opponent.speed
	_execute_next_turn(player_turn)

func _execute_next_turn(player_turn: bool):
    """Exécute le prochain tour avec délai"""
	if current_turn >= max_turns or not player.is_alive() or not opponent.is_alive():
		_finish_battle()
		return
	
	current_turn += 1
	emit_signal("turn_started", current_turn)
	
	# Exécuter l'attaque après un délai
	var attacker = player if player_turn else opponent
	var defender = opponent if player_turn else player
	
	_wait_then_call(0.3, func(): _execute_attack_with_delay(attacker, defender, player_turn))

func _execute_attack_with_delay(attacker: Combatant, defender: Combatant, next_player_turn: bool):
    """Exécute une attaque avec des délais intégrés"""
	_execute_attack(attacker, defender)
	
	# Vérifier si le combat continue
	if current_turn >= max_turns or not player.is_alive() or not opponent.is_alive():
		_wait_then_call(0.2, _finish_battle)
		return
	
	# Tour suivant avec alternance
	var next_turn = not next_player_turn
	if player.speed == opponent.speed:
		next_turn = (current_turn % 2 == 1)
	
	_wait_then_call(0.2, func(): _execute_next_turn(next_turn))

func _finish_battle():
    """Termine le combat et émet le résultat"""
	_wait_then_call(0.5, _emit_result)

func _emit_result():
    """Émet le résultat final"""
	var result = _determine_winner()
	emit_signal("battle_ended", result.winner, current_turn)
	emit_signal("battle_completed", result)
	_is_battling = false

# Helper pour créer un timer et appeler une fonction
func _wait_then_call(seconds: float, callback: Callable):
    """Crée un timer qui appelle le callback après le délai"""
	var adjusted_time = seconds / combat_speed
	var timer = get_tree().create_timer(adjusted_time)
	timer.timeout.connect(callback)

func _execute_attack(attacker: Combatant, defender: Combatant):
	# VÉRIFICATION: Attaquant a des items vivants
	if attacker.alive_items == null or attacker.alive_items.size() == 0:
		return
	
	# Choisir un item attaquant au hasard parmi les vivants
	var slot_idx = attacker.alive_items[randi() % attacker.alive_items.size()]
	
	# VÉRIFICATION: Slot valide
	if slot_idx < 0 or slot_idx >= attacker.tower.slots.size():
		return
	
	var item = attacker.tower.slots[slot_idx]
	
	if item == null:
		return
	
	var base_damage = item.get_total_stats().get("damage", 0)
	if base_damage == 0:
		base_damage = attacker.damage / max(1, attacker.alive_items.size())
	
	var actual_damage = defender.take_damage(base_damage)
	
	emit_signal("attack_made", attacker, defender, actual_damage)
	
	battle_log.append({
		"turn": current_turn,
		"attacker": "Player" if attacker.is_player else "Opponent",
		"item": item.item_data.name if item.item_data != null else "Unknown",
		"damage": actual_damage,
		"defender_health": defender.health
	})
	
	# Chance de détruire un item si dégâts importants
	if actual_damage > 15 and randf() < 0.3:
		_destroy_random_item(defender)

func _destroy_random_item(defender: Combatant):
	# VÉRIFICATION: Defender a des items
	if defender.alive_items == null or defender.alive_items.size() == 0:
		return
	
	var slot_to_destroy = defender.alive_items[randi() % defender.alive_items.size()]
	defender.alive_items.erase(slot_to_destroy)
	
	emit_signal("item_destroyed", defender.tower.slots[slot_to_destroy], slot_to_destroy)
	
	battle_log.append({
		"turn": current_turn,
		"destroyed_item": defender.tower.slots[slot_to_destroy].item_data.name if defender.tower.slots[slot_to_destroy] != null else "Unknown",
		"target": "Player" if defender.is_player else "Opponent"
	})

func _determine_winner() -> Dictionary:
	var winner = "draw"
	if player.health > opponent.health:
		winner = "player"
	elif opponent.health > player.health:
		winner = "opponent"
	
	return {
		"winner": winner,
		"player_health": player.health,
		"player_max_health": player.max_health,
		"opponent_health": opponent.health,
		"opponent_max_health": opponent.max_health,
		"turns": current_turn,
		"log": battle_log
	}

# Fonction legacy pour compatibilité (sans délais)
func simulate_battle(player_tower: TowerManager, opponent_tower: TowerManager) -> Dictionary:
    """Version instantanée du combat (sans délais, pour compatibilité)"""
	if player_tower == null or opponent_tower == null:
		push_error("BattleSimulator: Une des tours est null!")
		return {"winner": "draw", "player_health": 0, "opponent_health": 0, "turns": 0, "log": []}
	
	player = Combatant.new(player_tower, true)
	opponent = Combatant.new(opponent_tower, false)
	current_turn = 0
	battle_log.clear()
	
	emit_signal("battle_started")
	
	# Déterminer qui commence (plus de speed = commence)
	var player_turn = player.speed >= opponent.speed
	
	while current_turn < max_turns:
		if not player.is_alive() or not opponent.is_alive():
			break
		
		current_turn += 1
		emit_signal("turn_started", current_turn)
		
		if player_turn:
			_execute_attack(player, opponent)
		else:
			_execute_attack(opponent, player)
		
		player_turn = not player_turn
		
		# Si égalité de speed, alterner
		if player.speed == opponent.speed:
			player_turn = (current_turn % 2 == 1)
	
	var result = _determine_winner()
	emit_signal("battle_ended", result.winner, current_turn)
	
	return result
