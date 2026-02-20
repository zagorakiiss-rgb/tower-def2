extends Panel

@onready var items_container = $ItemsContainer
@onready var refresh_button = $Controls/RefreshButton
@onready var freeze_button = $Controls/FreezeButton
@onready var xp_button = $Controls/XPButton

var shop_manager: ShopManager
var item_buttons: Array = []

func _ready():
    refresh_button.pressed.connect(_on_refresh)
    freeze_button.pressed.connect(_on_freeze)
    xp_button.pressed.connect(_on_buy_xp)

func initialize(manager: ShopManager, item_db: Node = null):
    shop_manager = manager
    if item_db:
        shop_manager.item_db = item_db
    shop_manager.shop_refreshed.connect(_on_shop_refreshed)
    _clear_items()

func _clear_items():
    for child in items_container.get_children():
        child.queue_free()
    item_buttons.clear()

func _on_shop_refreshed(items: Array):
    call_deferred("_update_shop_display", items)

func _update_shop_display(items: Array):
    _clear_items()

    # VÉRIFICATION: Si items est vide, ne rien faire
    if items == null or items.size() == 0:
        var empty_label = Label.new()
        empty_label.text = "Boutique vide\n(Rafraîchissez)"
        empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        items_container.add_child(empty_label)
        return

    for i in range(items.size()):
        var item = items[i]
        if item == null:
            continue

        var btn = Button.new()
        btn.custom_minimum_size = Vector2(100, 120)
        btn.text = item.name + "\n" + str(shop_manager.get_item_cost(item)) + "💰"

        # Style selon rareté
        var colors = [Color.WHITE, Color.GREEN, Color.BLUE, Color.PURPLE, Color.GOLD]
        if item.rarity >= 0 and item.rarity < colors.size():
            btn.modulate = colors[item.rarity]

        btn.pressed.connect(func(): _on_item_clicked(i))

        # Tooltip - Correction pour PackedStringArray
        var tooltip = item.description + "\n"
        tooltip += _stats_to_string(item.base_stats)
        if item.synergy_tags.size() > 0:
            var tags_str = ""
            for j in range(item.synergy_tags.size()):
                if j > 0:
                    tags_str += ", "
                tags_str += item.synergy_tags[j]
            tooltip += "\nTags: " + tags_str
        btn.tooltip_text = tooltip

        items_container.add_child(btn)
        item_buttons.append(btn)

func _stats_to_string(stats: Dictionary) -> String:
    var result = ""
    for key in stats.keys():
        if stats[key] != 0:
            result += key.capitalize() + ": " + str(stats[key]) + "\n"
    return result

func _on_item_clicked(item_index: int):
    if shop_manager == null:
        return

    # VÉRIFICATION: Vérifier que l'index est valide
    if item_index < 0 or item_index >= shop_manager.available_items.size():
        print("ERREUR: Index d'item invalide: ", item_index)
        return

    # CORRECTION: Accéder via game_manager.tower_manager
    var game_main = get_parent()
    if game_main and game_main.game_manager and game_main.game_manager.tower_manager:
        # Chercher un slot vide
        var found_slot = false
        for i in range(game_main.game_manager.tower_manager.MAX_SLOTS):
            if game_main.game_manager.tower_manager.slots[i] == null:
                if shop_manager.buy_item(item_index, i):
                    # Mettre à jour l'affichage de la tour
                    var tower_ui = game_main.get_node_or_null("TowerUI")
                    if tower_ui:
                        tower_ui.update_display()
                found_slot = true
                return

        if not found_slot:
            print("Tour pleine! Vendez un item d'abord.")

func _on_refresh():
    if shop_manager:
        shop_manager.refresh_shop()

func _on_freeze():
    # TODO: Système de gel
    pass

func _on_buy_xp():
    if shop_manager:
        shop_manager.buy_xp()
