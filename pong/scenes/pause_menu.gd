extends ColorRect

# Ссылки на контейнер и кнопки
@onready var resume_btn = $VBoxContainer/ResumeButton
@onready var restart_btn = $VBoxContainer/RestartButton
@onready var menu_btn = $VBoxContainer/MenuButton
@onready var quit_btn = $VBoxContainer/QuitButton

func _ready():
	hide() # Гарантируем, что на старте меню скрыто
	
	# Подключаем нажатия кнопок
	resume_btn.pressed.connect(_on_resume_pressed)
	restart_btn.pressed.connect(_on_restart_pressed)
	menu_btn.pressed.connect(_on_menu_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)

# Отслеживаем нажатие клавиши Escape
func _unhandled_input(event):
	# "ui_cancel" в Godot по умолчанию назначен на клавишу Escape
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

# Функция включения/выключения паузы
func toggle_pause():
	var is_paused = not get_tree().paused
	get_tree().paused = is_paused # Замораживаем или размораживаем игру
	visible = is_paused           # Показываем или прячем меню

# 1. Кнопка «Продолжить»
func _on_resume_pressed():
	toggle_pause()

# 2. Кнопка «Начать заново»
func _on_restart_pressed():
	get_tree().paused = false # ВАЖНО: обязательно снимаем с паузы перед перезапуском!
	get_tree().reload_current_scene()

# 3. Кнопка «В главное меню»
func _on_menu_pressed():
	get_tree().paused = false # ВАЖНО: снимаем с паузы, чтобы меню не зависло
	get_tree().change_scene_to_file("res://Menu.tscn")

# 4. Кнопка «Выход из игры»
func _on_quit_pressed():
	get_tree().quit()
