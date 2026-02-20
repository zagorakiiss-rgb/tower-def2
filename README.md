# 🏰 TowerBattler

Un autobattler PvP asynchrone inspiré de "The Oaken Tower", développé avec Godot 4.x.

## 📋 Description

TowerBattler est un jeu de stratégie où vous construisez une tour d'objets qui combattent automatiquement contre d'autres joueurs. Le gameplay se concentre sur :

- **Construction de tour** : Empilez jusqu'à 7 objets dans votre tour
- **Système de boutique** : Achetez, vendez et fusionnez des objets
- **Synergies** : Combinez des objets avec des tags similaires pour des bonus puissants
- **Fusions Triple** : 3 objets identiques fusionnent en une version surpuissante
- **Combat automatique** : Vos créations combattent sans votre intervention

## 🎮 Contrôles

- **Clic gauche** : Sélectionner/Acheter/Déplacer
- **Clic droit** : Vendre un objet (dans la tour)

## 🗂 Structure du Projet

```
TowerBattler/
├── project.godot          # Fichier projet Godot
├── assets/
│   ├── sprites/
│   │   ├── items/         # 17 sprites d'objets (32x32)
│   │   ├── tilesets/      # Tileset de terrain (64x64)
│   │   └── *.png          # Effets visuels
│   └── fonts/             # Polices (optionnel)
├── scenes/
│   ├── main_menu.tscn     # Menu principal
│   ├── game_main.tscn     # Scène principale du jeu
│   ├── shop_ui.tscn       # Interface de boutique
│   ├── tower_ui.tscn      # Interface de tour
│   └── battle_ui.tscn     # Visualisation des combats
├── scripts/
│   ├── game_manager.gd    # Gestionnaire principal
│   ├── tower_manager.gd   # Logique de la tour
│   ├── shop_manager.gd    # Logique de la boutique
│   ├── battle_simulator.gd # Simulation de combat
│   ├── item_database.gd   # Base de données des objets
│   └── *_ui.gd            # Scripts d'interface
└── resources/
    └── item_data.gd       # Ressource ItemData
```

## 🚀 Installation

1. **Prérequis** : Godot 4.2+ (Standard or .NET)
2. **Cloner/Extraire** le projet dans un dossier
3. **Ouvrir** `project.godot` avec Godot
4. **Lancer** la scène principale (F5)

## 🎯 Comment Jouer

### Phase de Boutique
1. **Achetez** des objets avec vos pièces d'or 💰
2. **Placez** les objets dans votre tour (7 emplacements)
3. **Fusionnez** 3 objets identiques pour créer une version triple ⭐
4. **Rafraîchissez** la boutique pour 2💰 si vous n'aimez pas les objets proposés
5. **Montez de niveau** pour 4💰 pour débloquer des objets plus rares

### Phase de Combat
- Votre tour combat automatiquement contre un adversaire
- Le vainqueur inflige des dégâts au perdant
- 3 défaites = Game Over

### Synergies à Exploiter
- **🗡 Armes** (2+) : Bonus de dégâts
- **🛡 Armures** (2+) : Bonus de défense
- **🔥 Feu** (2+) : Dégâts de brûlure
- **❄ Glace** (2+) : Ralentissement
- **✨ Magie** (2+) : Régénération de mana

## 🛠 Objets Disponibles

### Épées
- `sword_iron` : Épée de Fer (Commun)
- `sword_fire` : Épée de Feu (Rare) 
- `sword_ice` : Épée de Glace (Rare)

### Boucliers
- `shield_wood` : Bouclier en Bois (Commun)
- `shield_steel` : Bouclier d'Acier (Inhabituel)
- `shield_magic` : Bouclier Magique (Épique)

### Potions
- `potion_health` : Potion de Soin (Commun)
- `potion_mana` : Potion de Mana (Commun)

### Arcs
- `bow_wood` : Arc en Bois (Commun)
- `bow_elven` : Arc Elfique (Rare)

### Bâtons
- `staff_arcane` : Bâton Arcanique (Rare)
- `staff_nature` : Bâton de la Nature (Rare)

### Armures
- `armor_leather` : Armure de Cuir (Commun)
- `armor_plate` : Armure de Plaque (Inhabituel)
- `armor_dragon` : Armure de Dragon (Légendaire)

### Accessoires
- `ring_gold` : Anneau d'Or (Inhabituel)
- `ring_silver` : Anneau d'Argent (Inhabituel)

## 🔧 Modification & Extension

### Ajouter un nouvel objet

1. Créer un sprite 32x32 dans `assets/sprites/items/`
2. Ajouter dans `scripts/item_database.gd` :
```gdscript
_add_item("mon_objet", "Nom d'affichage", "Description", 
          0, # Rareté (0-4)
          {"damage": 10, "health": 0}, # Stats
          ["weapon", "fire"], # Tags
          "res://assets/sprites/items/mon_objet.png") # Chemin sprite
```

### Ajouter une nouvelle synergie

Modifier `tower_manager.gd`, fonction `get_active_synergies()` :
```gdscript
if tag_counts[tag] >= 2:
    synergies[tag] = tag_counts[tag]
    # Appliquer bonus selon le tag
    if tag == "mon_tag":
        # Logique de bonus
        pass
```

## 🐛 Debug & Cheat Codes (en développement)

- **F1** : +10 or (si implémenté)
- **F2** : Niveau suivant (si implémenté)

## 📝 TODO / Améliorations Futures

- [ ] Système de sauvegarde
- [ ] Multi-joueur asynchrone réel (backend)
- [ ] Plus d'effets visuels (particules, animations)
- [ ] Système de son
- [ ] Équilibrage avancé
- [ ] Mode histoire
- [ ] Collection déblocable

## 📜 Licence

Projet éducatif. Assets générés par code (Pillow).

## 🙏 Crédits

Inspiré par **The Oaken Tower** sur Steam.
Développé avec **Godot Engine 4.x**.
