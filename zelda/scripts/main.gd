extends Node2D

const ROOMS = [
	preload("res://scenes/meadow.tscn"),
	preload("res://scenes/forest.tscn"),
	preload("res://scenes/marsh.tscn"),
	preload("res://scenes/ruins.tscn"),
	preload("res://scenes/cave.tscn"),
	preload("res://scenes/sanctuary.tscn")
]
const NAMES = ["Луг", "Лес", "Болото", "Руины", "Пещера", "Святилище"]
var rooms = []
var area = 0
var finished = false
var message_time = 0.0

func _ready():
	for scene in ROOMS:
		rooms.append(scene.instantiate())
	get_tree().paused = true
	load_room(0, Vector2(48, 112))
	update_hud()

func _exit_tree():
	for room in rooms:
		if is_instance_valid(room) and room.get_parent() == null:
			room.free()

func load_room(number, spawn):
	for child in $Room.get_children():
		$Room.remove_child(child)
	area = number
	$Room.add_child(rooms[area])
	$Player.position = spawn
	$HUD/Area.text = NAMES[area]
	message("Бейте сундуки, ищите реликвии" if area < 5 else "Победите стража!")

func _physics_process(delta):
	if get_tree().paused:
		return
	message_time -= delta
	if message_time <= 0:
		$HUD/Message.hide()
	if area < 5 and $Player.position.x > 309:
		if area == 4 and $Player.relics < 3:
			$Player.position.x = 300
			message("Нужны все 3 реликвии!")
		else:
			load_room(area + 1, Vector2(18, 112))
	elif area > 0 and $Player.position.x < 11:
		load_room(area - 1, Vector2(302, 112))

func update_hud():
	$HUD/Health.text = "HP: %d/10" % $Player.health
	$HUD/Relics.text = "Реликвии: %d/3" % $Player.relics
	$HUD/Weapons.text = "%s %d  |  %s %d" % [$Player.weapon, $Player.sword_damage, $Player.bow, $Player.bow_damage]

func message(text):
	$HUD/Message.text = text
	$HUD/Message.show()
	message_time = 2.5

func _on_health_changed(_value):
	update_hud()

func victory():
	finished = true
	get_tree().paused = true
	$HUD/Menu/Title.text = "Победа!"
	$HUD/Menu/Goal.text = "Страж побеждён!"
	$HUD/Menu/Start.text = "Заново"
	$HUD/Menu.show()

func _on_defeated():
	finished = true
	get_tree().paused = true
	$HUD/Menu/Title.text = "Поражение"
	$HUD/Menu/Start.text = "Заново"
	$HUD/Menu.show()

func _on_start_pressed():
	if finished:
		get_tree().paused = false
		get_tree().reload_current_scene()
		return
	$HUD/Menu.hide()
	get_tree().paused = false

func _on_quit_pressed():
	get_tree().quit()

func _unhandled_input(event):
	if event.is_action_pressed("pause") and not finished:
		get_tree().paused = not get_tree().paused
		$HUD/Menu.visible = get_tree().paused
		$HUD/Menu/Title.text = "Пауза"
		$HUD/Menu/Start.text = "Продолжить"
