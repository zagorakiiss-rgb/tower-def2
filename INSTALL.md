# 🚀 Guide d'Installation - TowerBattler

## Méthode 1: Ouvrir avec Godot Engine (Recommandé)

### Étape 1: Télécharger Godot
1. Allez sur https://godotengine.org/
2. Téléchargez **Godot 4.2 ou supérieur** (Standard, pas .NET sauf si vous préférez C#)
3. Exécutez l'éditeur Godot

### Étape 2: Importer le Projet
1. Dans le Project Manager de Godot, cliquez sur **"Import"**
2. Naviguez jusqu'au dossier `TowerBattler/`
3. Sélectionnez le fichier `project.godot`
4. Cliquez **"Import & Edit"**

### Étape 3: Lancer le Jeu
- Appuyez sur **F5** ou cliquez sur le bouton Play (▶) en haut à droite

## Méthode 2: Exportation (pour distribution)

### Exporter pour Windows
```bash
# Dans Godot: Project > Export > Add > Windows Desktop
# Cliquez "Export Project" et choisissez un dossier de sortie
```

### Exporter pour Web (HTML5)
```bash
# Dans Godot: Project > Export > Add > Web
# Assurez-vous d'avoir les templates d'export web installés
# Exportez et hébergez sur itch.io ou GitHub Pages
```

## Structure Importante

### Fichiers Critiques
- `project.godot` - Fichier racine (ne pas déplacer seul)
- `scripts/game_manager.gd` - Cœur du jeu
- `assets/sprites/items/` - Tous les sprites d'objets

### Organisation des Scènes
```
main_menu.tscn
    └── Boutons: Start, Collection, Settings, Quit

game_main.tscn (principale)
    ├── TopBar (Or, Niveau, Round)
    ├── ShopUI (Boutique en bas)
    ├── TowerUI (Tour à droite)
    ├── BattleButton (Lancer combat)
    └── BattleUI (Overlay de combat)
```

## 🎮 Contrôles en Jeu

| Action | Contrôle |
|--------|----------|
| Acheter objet | Clic gauche sur item dans boutique |
| Placer objet | Clic gauche sur emplacement vide |
| Vendre objet | Clic droit sur item dans tour |
| Rafraîchir shop | Bouton "Rafraîchir" (-2💰) |
| Monter niveau | Bouton "XP" (-4💰) |
| Lancer combat | Bouton "COMBAT" |

## 🔧 Dépannage

### Problème: "Cannot load resource"
**Solution**: Vérifiez que tous les dossiers `assets/`, `scripts/`, `scenes/` sont au même niveau que `project.godot`

### Problème: Les sprites sont flous
**Solution**: Dans Godot, allez dans Project Settings > Rendering > Textures > Default Texture Filter = Nearest

### Problème: Erreurs de script
**Solution**: Assurez-vous d'utiliser Godot 4.x (pas 3.x). Vérifiez l'onglet "Errors" en bas de l'éditeur.

## 📝 Checklist avant de jouer

- [ ] Godot 4.2+ installé
- [ ] Projet importé sans erreurs
- [ ] Dans l'éditeur: aucune erreur rouge dans le panneau inférieur
- [ ] Scène principale: `main_menu.tscn` est définie (Project > Project Settings > Application > Run > Main Scene)

## 🎯 Développement Futur

Pour modifier le jeu:
1. **Ajouter un objet**: Copiez un sprite existant, modifiez-le, ajoutez-le dans `item_database.gd`
2. **Changer les stats**: Modifiez `base_stats` dans `item_database.gd`
3. **Nouvelle synergie**: Modifiez `get_active_synergies()` dans `tower_manager.gd`

## 📞 Support

Si vous rencontrez des problèmes:
1. Vérifiez que tous les fichiers sont présents (45 fichiers au total)
2. Redémarrez Godot
3. Supprimez le dossier `.godot/` (sera régénéré)
4. Réimportez le projet

---
**Version**: 1.0 MVP
**Moteur**: Godot 4.2+
**Résolution recommandée**: 1280x720
