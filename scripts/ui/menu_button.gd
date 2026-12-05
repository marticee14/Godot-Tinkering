extends Button

@onready var idle: Control = $Idle
@onready var pressed_visual: Control = $Pressed


func _ready() -> void:
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)


func _on_button_down() -> void:
	print("Button Down")
	idle.hide()
	pressed_visual.show()


func _on_button_up() -> void:
	print("Button Up")
	idle.show()
	pressed_visual.hide()
