extends Control

const GAME_SCENE: String = "res://scenes/game.tscn"

@onready var menu_dialogs = $MenuDialogs

func _on_start_button_pressed() -> void:
	print("Start Button Pressed")
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_options_button_pressed() -> void: 
	print("Options menu not yet implemented.")
	menu_dialogs.show_options()

func _on_exit_button_pressed() -> void:
	print("Exit Button Pressed")
	menu_dialogs.show_exit()
