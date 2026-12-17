extends Control

@onready var main_menu = $MainMenu
@onready var difficulty_menu = $DifficultyMenu
@onready var background_menu = $BackgroundMenu

# Картинки фонов (проверь свои пути!)
var bg1 = preload("res://assets/bg1.png")
var bg2 = preload("res://assets/bg2.png")
var bg3 = preload("res://assets/bg3.png")

var came_from_pvp: bool = false

func _ready():
	# 1. Главное меню
	$MainMenu/PlayButton.pressed.connect(_on_singleplayer_clicked)
	$MainMenu/PvPButton.pressed.connect(_on_pvp_clicked)
	$MainMenu/QuitButton.pressed.connect(_on_quit_clicked)
	
	# 2. Меню сложностей
	$DifficultyMenu/EasyButton.pressed.connect(func(): _on_difficulty_chosen("easy"))
	$DifficultyMenu/MediumButton.pressed.connect(func(): _on_difficulty_chosen("medium"))
	$DifficultyMenu/HardButton.pressed.connect(func(): _on_difficulty_chosen("hard"))
	$DifficultyMenu/BackButton.pressed.connect(_on_difficulty_back_clicked)
	
	# 3. Кнопки фонов (с учетом рамок Frame)
	var btn1 = $BackgroundMenu/PreviewsContainer/Frame1/BgButton1
	var btn2 = $BackgroundMenu/PreviewsContainer/Frame2/BgButton2
	var btn3 = $BackgroundMenu/PreviewsContainer/Frame3/BgButton3
	
	btn1.pressed.connect(func(): start_game_with_bg(bg1))
	btn2.pressed.connect(func(): start_game_with_bg(bg2))
	btn3.pressed.connect(func(): start_game_with_bg(bg3))
	$BackgroundMenu/BackButton.pressed.connect(_on_bg_back_clicked)
	
	# Включаем интерактивные эффекты наведения и нажатия
	setup_button_effects(btn1)
	setup_button_effects(btn2)
	setup_button_effects(btn3)

# Функция оживления кнопок (Зум, яркость, продавливание при клике)
func setup_button_effects(btn: TextureButton):
	# Указываем центр кнопки (половина от размера 220x130), чтобы она увеличивалась из середины
	btn.pivot_offset = Vector2(110, 65)

	# 1. Наведение мыши (плавный зум + подсветка)
	btn.mouse_entered.connect(func():
		var tween = create_tween().set_parallel(true)
		tween.tween_property(btn, "scale", Vector2(1.06, 1.06), 0.15)
		tween.tween_property(btn, "modulate", Color(1.2, 1.2, 1.2), 0.15)
	)

	# 2. Увод мыши (возврат в обычное состояние)
	btn.mouse_exited.connect(func():
		var tween = create_tween().set_parallel(true)
		tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.15)
		tween.tween_property(btn, "modulate", Color.WHITE, 0.15)
	)

	# 3. Нажатие мыши (эффект нажатия: слегка сжимается)
	btn.button_down.connect(func():
		var tween = create_tween()
		tween.tween_property(btn, "scale", Vector2(0.95, 0.95), 0.05)
	)

	# 4. Отпускание клика
	btn.button_up.connect(func():
		var tween = create_tween()
		tween.tween_property(btn, "scale", Vector2(1.06, 1.06), 0.05)
	)

# --- ПЕРЕХОДЫ МЕЖДУ ЭКРАНАМИ ---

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
