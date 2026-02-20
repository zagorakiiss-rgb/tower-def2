extends Control

# CORRECTION: Rendre game_manager accessible depuis les scripts UI
var game_manager: GameManager

@onready var round_label = $TopBar/RoundLabel
@onready var gold_label = $TopBar/GoldLabel
@onready var level_label = $TopBar/LevelLabel
@onready var shop_ui = $ShopUI
@onready var tower_ui = $TowerUI
@onready var battle_button = $BattleButton
@onready var battle_ui = $BattleUI

func _ready():
	game_manager = GameManager.new()
	add_child(game_manager)

	# Connexions
	game_manager.round_started.connect(_on_round_started)
	game_manager.state_changed.connect(_on_state_changed)
	battle_button.pressed.connect(_on_battle_pressed)

	# Initialiser les UI avec la référence à item_database
	shop_ui.initialize(game_manager.shop_manager, game_manager.item_database)
	tower_ui.initialize(game_manager.tower_manager)

	# Connecter les signaux économiques
	game_manager.shop_manager.gold_changed.connect(_on_gold_changed)
	game_manager.shop_manager.xp_changed.connect(_on_xp_changed)

	# Démarrer
	game_manager.start_new_game()

func _on_round_started(round_num: int):
	round_label.text = "Round: " + str(round_num)
	battle_ui.visible = false
	shop_ui.visible = true
	tower_ui.visible = true
	battle_button.visible = true

	# Mettre à jour l'affichage
	_on_gold_changed(game_manager.tower_manager.current_gold)
	tower_ui.update_display()

func _on_state_changed(state):
	match state:
		GameManager.GameState.SHOP_PHASE:
			battle_ui.visible = false
			shop_ui.visible = true
			tower_ui.visible = true
			battle_button.visible = true
		GameManager.GameState.BATTLE_PHASE:
			shop_ui.visible = false
			battle_button.visible = false
			battle_ui.visible = true
			battle_ui.start_battle(game_manager)

func _on_battle_pressed():
	game_manager.end_shop_phase()

func _on_gold_changed(amount: int):
	gold_label.text = "💰 " + str(amount)

func _on_xp_changed(level: int, tier: int):
	level_label.text = "Level: " + str(level) + " (Tier " + str(tier) + ")"
