extends Node2D

@export var level_number := 1
@export var level_name := "Луговые острова"
@export_file("*.tscn") var next_level := ""
@export var sky_color := Color(0.4, 0.7, 0.93)
@export var hill_tint := Color.WHITE
@export var ground_gaps: Array[Vector2i] = []
@export var extra_coins := PackedVector2Array()

var coins := 0
var total_coins := 0
var counter: Label
var won := false

func sprite(asset: String, parent: Node, pos: Vector2) -> Sprite2D:
	var art := Sprite2D.new()
	art.texture = load("res://assets/" + asset + ".svg")
	art.position = pos
	parent.add_child(art)
	return art

func _ready() -> void:
	$ParallaxBackground/Sky/SkyRect.color = sky_color
	for child in $ParallaxBackground/Mountains.get_children():
		child.hide()
	for child in $ParallaxBackground/Bushes.get_children():
		child.hide()
	for i in range(10):
		var hill := sprite("hill", $ParallaxBackground/Mountains, Vector2(i * 350, 510))
		hill.modulate = hill_tint
		sprite("cloud", $ParallaxBackground/Sky, Vector2(i * 370 + 100, 130 + (i % 3) * 45))
	create_ground_tiles()
	for i in range(1, 8):
		var platform := get_node("Platform" + str(i))
		for j in range(3):
			add_coin(platform.position + Vector2(j * 50 - 50, -50))
	for coin_position in extra_coins:
		add_coin(coin_position)
	var level_title := "%s   /   1–%d" % [level_name, level_number]
	$UI/Controls.text = level_title.to_upper() + "\nA D / ← →  движение    Shift  бег    W / ↑ / Space  прыжок    Esc  пауза"
	$UI/Controls.position = Vector2(28, 22)
	$PauseMenu.set_level_title(level_title)
	counter = Label.new()
	counter.position = Vector2(1020, 24)
	counter.add_theme_font_size_override("font_size", 24)
	counter.add_theme_color_override("font_color", Color("29334b"))
	$UI.add_child(counter)
	update_counter()
	create_finish_flag()


func create_ground_tiles() -> void:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(80, 160)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load("res://assets/ground.svg")
	atlas.texture_region_size = Vector2i(80, 160)
	atlas.create_tile(Vector2i(0, 0))
	tile_set.add_source(atlas, 0)
	$GroundTiles.tile_set = tile_set
	var first_tile := 0
	for gap in ground_gaps:
		add_ground_strip(first_tile, gap.x)
		first_tile = gap.y
	add_ground_strip(first_tile, 50)

func add_ground_strip(first_tile: int, end_tile: int) -> void:
	for x in range(first_tile, end_tile):
		$GroundTiles.set_cell(Vector2i(x, 4), 0, Vector2i(0, 0))
	var width := (end_tile - first_tile) * 80.0
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 40)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(first_tile * 80 + width / 2.0, 20)
	$Ground.add_child(collision)

func add_coin(pos):
	var coin = preload("res://scenes/Coin.tscn").instantiate()
	coin.position = pos
	coin.collected.connect(on_coin_collected)
	add_child(coin)
	total_coins += 1

func on_coin_collected():
	coins += 1
	update_counter()

func update_counter() -> void:
	counter.text = "МОНЕТЫ  %02d / %02d" % [coins, total_coins]
	if coins == total_coins:
		counter.text = "ВСЕ МОНЕТЫ!"
	var player := $Player
	if player.star_time > 0.0:
		counter.text += "\nЗВЕЗДА: %d с" % ceili(player.star_time)
	elif player.big:
		counter.text += "\nСУПЕР-ГЕРОЙ"

func _process(_delta: float) -> void:
	update_counter()

func create_finish_flag() -> void:
	var goal := Area2D.new()
	goal.position = Vector2(3850, 660)
	goal.collision_layer = 0
	goal.collision_mask = 1
	add_child(goal)
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(60, 300)
	shape.shape = rectangle
	shape.position.y = -130.0
	goal.add_child(shape)
	var pole := Polygon2D.new()
	pole.polygon = PackedVector2Array([Vector2(-4, -155), Vector2(4, -155), Vector2(4, 20), Vector2(-4, 20)])
	pole.color = Color("fff3d4")
	goal.add_child(pole)
	var flag := Polygon2D.new()
	flag.polygon = PackedVector2Array([Vector2(4, -150), Vector2(65, -135), Vector2(4, -115)])
	flag.color = Color("ed694e")
	goal.add_child(flag)
	goal.body_entered.connect(on_finish_reached)

func on_finish_reached(body: Node2D) -> void:
	if won or body != $Player:
		return
	won = true
	$PauseMenu.set_process_input(false)
	get_tree().paused = true
	show_win_screen()

func show_win_screen() -> void:
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	layer.layer = 20
	add_child(layer)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.08, 0.13, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	center.add_child(box)
	var title := Label.new()
	title.text = "ВСЕ УРОВНИ ПРОЙДЕНЫ!" if next_level.is_empty() else "УРОВЕНЬ 1–%d ПРОЙДЕН!" % level_number
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color("ffdb68"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var button := Button.new()
	button.text = "Играть с первого уровня" if next_level.is_empty() else "Следующий уровень"
	button.custom_minimum_size = Vector2(280, 56)
	button.pressed.connect(continue_game)
	box.add_child(button)
	button.grab_focus()
	var menu_button := Button.new()
	menu_button.text = "В главное меню"
	menu_button.custom_minimum_size = Vector2(280, 56)
	menu_button.pressed.connect(go_to_menu)
	box.add_child(menu_button)

func continue_game() -> void:
	get_tree().paused = false
	if next_level.is_empty():
		get_tree().change_scene_to_file("res://scenes/Main.tscn")
	else:
		get_tree().change_scene_to_file(next_level)

func go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/StartMenu.tscn")
