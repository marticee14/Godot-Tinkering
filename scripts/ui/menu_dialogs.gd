extends Node

@onready var options_dialog: AcceptDialog = $OptionsDialog
@onready var exit_dialog: ConfirmationDialog = $ExitDialog


func _ready() -> void: 
	exit_dialog.confirmed.connect(_on_exit_dialog_confirmed)


func show_options() -> void:
	options_dialog.popup_centered()


func show_exit() -> void: 
	exit_dialog.popup_centered()


func is_dialog_open() -> bool: 
	return options_dialog.visible or exit_dialog.visible


func _on_exit_dialog_confirmed() -> void: 
	get_tree().quit()
