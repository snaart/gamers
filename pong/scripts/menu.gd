extends Control

@onready var main_menu = $MainMenu
@onready var difficulty_menu = $DifficultyMenu
@onready var background_menu = $BackgroundMenu

var bg1 = preload("res://assets/bg1.png")
var bg2 = preload("res://assets/bg2.png")
var bg3 = preload("res://assets/bg3.png")

var came_from_pvp: bool = false

func _ready():
	$MainMenu/PlayButton.pressed.connect(_on_singleplayer_clicked)
	$MainMenu/PvPButton.pressed.connect(_on_pvp_clicked)
	$MainMenu/QuitButton.pressed.connect(_on_quit_clicked)

	$DifficultyMenu/EasyButton.pressed.connect(func(): _on_difficulty_chosen("easy"))
	$DifficultyMenu/MediumButton.pressed.connect(func(): _on_difficulty_chosen("medium"))
	$DifficultyMenu/HardButton.pressed.connect(func(): _on_difficulty_chosen("hard"))
	$DifficultyMenu/BackButton.pressed.connect(_on_difficulty_back_clicked)

	var btn1 = $BackgroundMenu/PreviewsContainer/Frame1/BgButton1
	var btn2 = $BackgroundMenu/PreviewsContainer/Frame2/BgButton2
	var btn3 = $BackgroundMenu/PreviewsContainer/Frame3/BgButton3

	btn1.pressed.connect(func(): start_game_with_bg(bg1))
	btn2.pressed.connect(func(): start_game_with_bg(bg2))
	btn3.pressed.connect(func(): start_game_with_bg(bg3))
	$BackgroundMenu/BackButton.pressed.connect(_on_bg_back_clicked)

	setup_button_effects(btn1)
	setup_button_effects(btn2)
	setup_button_effects(btn3)

func setup_button_effects(btn: TextureButton):
	btn.pivot_offset = btn.size / 2.0
	btn.mouse_entered.connect(func(): animate_button(btn, 1.06, Color(1.2, 1.2, 1.2), 0.15))
	btn.mouse_exited.connect(func(): animate_button(btn, 1.0, Color.WHITE, 0.15))
	btn.button_down.connect(func(): animate_button(btn, 0.95, Color.WHITE, 0.05))
	btn.button_up.connect(func():
		var hovered = btn.is_hovered()
		animate_button(btn, 1.06 if hovered else 1.0, Color(1.2, 1.2, 1.2) if hovered else Color.WHITE, 0.05)
	)

func animate_button(btn: TextureButton, zoom: float, tint: Color, duration: float):
	if btn.has_meta("tween"):
		btn.get_meta("tween").kill()
	var tween = create_tween().set_parallel(true)
	btn.set_meta("tween", tween)
	tween.tween_property(btn, "scale", Vector2.ONE * zoom, duration)
	tween.tween_property(btn, "modulate", tint, duration)

func _on_singleplayer_clicked():
	came_from_pvp = false
	main_menu.hide()
	difficulty_menu.show()

func _on_pvp_clicked():
	came_from_pvp = true
	Global.is_pvp = true
	main_menu.hide()
	background_menu.show()

func _on_difficulty_chosen(diff: String):
	Global.is_pvp = false
	Global.difficulty = diff
	difficulty_menu.hide()
	background_menu.show()

func _on_difficulty_back_clicked():
	difficulty_menu.hide()
	main_menu.show()

func _on_bg_back_clicked():
	background_menu.hide()
	if came_from_pvp:
		main_menu.show()
	else:
		difficulty_menu.show()

func start_game_with_bg(chosen_texture: Texture2D):
	Global.selected_background = chosen_texture
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_quit_clicked():
	get_tree().quit()
