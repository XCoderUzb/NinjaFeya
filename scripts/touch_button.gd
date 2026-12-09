extends Button

@export var action: String = ""

func _ready() -> void:
	button_down.connect(func(): Input.action_press(action))
	button_up.connect(func(): Input.action_release(action))
