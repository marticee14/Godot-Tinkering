extends CanvasLayer

const MAIN_MENU_SCENE: String = "res://scenes/main_menu.tscn"

@onready var overlay: ColorRect = $Overlay
@onready var menu_dialogs = $MenuDialogs


func _ready() -> void:
	overlay.hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if menu_dialogs.is_dialog_open():
			return
		
		set_paused(not get_tree().paused)
		get_viewport().set_input_as_handled()


func set_paused(is_paused: bool) -> void:
	get_tree().paused = is_paused
	overlay.visible = is_paused


func _on_resume_button_pressed() -> void:
	set_paused(false)


func _on_options_button_pressed() -> void:
	menu_dialogs.show_options()


func _on_main_menu_button_pressed() -> void:
	set_paused(false)
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _on_exit_button_pressed() -> void:
	menu_dialogs.show_exit()
