extends Control

func _ready():
	$VBoxContainer/StartButton.pressed.connect(_on_start)
	$VBoxContainer/CollectionButton.pressed.connect(_on_collection)
	$VBoxContainer/SettingsButton.pressed.connect(_on_settings)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit)

func _on_start():
	get_tree().change_scene_to_file("res://scenes/game_main.tscn")

func _on_collection():
	# TODO: Scène de collection
	pass

func _on_settings():
	# TODO: Menu options
	pass

func _on_quit():
	get_tree().quit()
