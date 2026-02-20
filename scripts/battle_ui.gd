extends Control

@onready var player_health = $PlayerTower/PlayerHealth
@onready var enemy_health = $EnemyTower/EnemyHealth
@onready var log_label = $BattleLog/LogLabel
@onready var turn_label = $TurnLabel
@onready var result_panel = $ResultPanel
@onready var result_label = $ResultPanel/ResultLabel
@onready var continue_button = $ResultPanel/ContinueButton

var game_manager: GameManager
var battle_sim: BattleSimulator
var is_battling: bool = false

func _ready():
    continue_button.pressed.connect(_on_continue)
    visible = false

func start_battle(gm: GameManager):
    game_manager = gm
    battle_sim = gm.battle_simulator

    visible = true
    result_panel.visible = false
    is_battling = true

    # Connecter signaux
    battle_sim.battle_started.connect(_on_battle_started)
    battle_sim.turn_started.connect(_on_turn_started)
    battle_sim.attack_made.connect(_on_attack_made)
    battle_sim.battle_ended.connect(_on_battle_ended)

    # Reset UI
    log_label.text = "Le combat commence!\n"

func _on_battle_started():
    var p_stats = game_manager.tower_manager.calculate_total_stats()
    player_health.max_value = p_stats.health
    player_health.value = p_stats.health

    # Pour l'ennemi, on simule des stats visibles
    enemy_health.max_value = 100
    enemy_health.value = 100

func _on_turn_started(turn: int):
    turn_label.text = "Tour " + str(turn)

func _on_attack_made(attacker, defender, damage: int):
    var attacker_name = "Vous" if attacker.is_player else "L'ennemi"
    var log_text = attacker_name + " inflige " + str(damage) + " dégâts!"
    log_label.text += log_text + "\n"

    # Mettre à jour les barres de vie
    if defender.is_player:
        player_health.value = defender.health
    else:
        enemy_health.value = defender.health

    # Effet visuel simple (flash)
    if defender.is_player:
        player_health.modulate = Color(1, 0.5, 0.5)
        await get_tree().create_timer(0.1).timeout
        player_health.modulate = Color(1, 1, 1)
    else:
        enemy_health.modulate = Color(1, 0.5, 0.5)
        await get_tree().create_timer(0.1).timeout
        enemy_health.modulate = Color(1, 1, 1)

func _on_battle_ended(winner: String, turns: int):
    is_battling = false
    result_panel.visible = true

    match winner:
        "player":
            result_label.text = "🏆 VICTOIRE!"
            result_label.modulate = Color.GREEN
        "opponent":
            result_label.text = "💀 DÉFAITE..."
            result_label.modulate = Color.RED
        _:
            result_label.text = "🤝 ÉGALITÉ"
            result_label.modulate = Color.YELLOW

    log_label.text += "\nCombat terminé en " + str(turns) + " tours."

func _on_continue():
    result_panel.visible = false
    visible = false
    # Le game manager gère déjà la transition
