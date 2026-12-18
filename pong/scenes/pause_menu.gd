extends ColorRect

@onready var game = get_node("../..")

func _ready():
	hide()
	$VBoxContainer/ResumeButton.pressed.connect(game.toggle_pause)
	$VBoxContainer/RestartButton.pressed.connect(game.restart)
	$VBoxContainer/MenuButton.pressed.connect(game.go_to_menu)
	$VBoxContainer/QuitButton.pressed.connect(get_tree().quit)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		game.toggle_pause()
		get_viewport().set_input_as_handled()
