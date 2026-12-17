extends Control

func _ready() -> void:
	$Center/Panel/Margin/Buttons/Start.pressed.connect(start_game)
	$Center/Panel/Margin/Buttons/Quit.pressed.connect(quit_game)
	$Center/Panel/Margin/Buttons/Start.grab_focus()

func start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func quit_game() -> void:
	get_tree().quit()
