class_name ItemData
extends Resource

@export var id: String
@export var name: String
@export var description: String
@export var rarity: int  # 0=Common, 1=Uncommon, 2=Rare, 3=Epic, 4=Legendary
@export var base_stats: Dictionary = {"damage": 0, "health": 0, "defense": 0, "speed": 0}

# Correction: Utiliser PackedStringArray au lieu de Array[String]
# PackedStringArray est le type natif Godot pour les tableaux de strings dans les Resources
@export var synergy_tags: PackedStringArray

@export var special_effect: String = ""
@export var texture_path: String = ""
@export var triple_upgrade_id: String = ""

func _init():
    # Initialiser les valeurs par défaut si null
    if synergy_tags == null:
        synergy_tags = PackedStringArray()
    if base_stats == null:
        base_stats = {"damage": 0, "health": 0, "defense": 0, "speed": 0}

func get_display_name() -> String:
    var rarity_prefix = ["", "[Uncommon] ", "[Rare] ", "[Epic] ", "[Legendary] "][rarity]
    return rarity_prefix + name
