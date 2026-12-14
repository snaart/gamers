extends Node2D

const CAPSULE_SCENE := preload("res://scenes/capsule.tscn")
const Capsule := preload("res://scripts/capsule.gd")
const MAX_PULL := 96.0
const GROUND_Y := 434.0
const NAMES := ["Искра", "Стриж", "Комета"]
const ABILITIES := ["лазеры вокруг", "рывок вперёд", "пике с ударной волной"]

@export var layout: PackedScene
@export var level_number := 1
@export var level_name: String
@export var capsule_textures: Array[Texture2D]
@export_range(0.25, 1.0, 0.05) var flight_time_scale := 0.5
@export var landscape_tint := Color.WHITE

@onready var rest: Vector2 = $Perch.position
@onready var band: Line2D = $Band
@onready var camera: Camera2D = $Camera2D
@onready var queue: HBoxContainer = $Queue
@onready var status: Label = $HUD/Info/Status
@onready var hint: Label = $HUD/Info/Hint
@onready var shot_timer: Timer = $ShotTimer
@onready var normal_time_scale := Engine.time_scale

var gravity := float(ProjectSettings.get_setting("physics/2d/default_gravity"))
var available: Array[int] = [0, 1, 2]
var capsule: Capsule
var selected := 0
var dragging := false
var won := false
var enemies := 0


func _ready() -> void:
	var blocks := layout.instantiate()
	add_child(blocks)
	$Landscape.modulate = landscape_tint
	for target in blocks.get_children():
		if target.is_in_group("targets") and target.enemy:
			enemies += 1
			target.defeated.connect(_on_enemy_defeated)
	for index in range(NAMES.size()):
		var button := TextureButton.new()
		button.texture_normal = capsule_textures[index]
		button.ignore_texture_size = true
		button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		button.custom_minimum_size = Vector2(39, 39)
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = NAMES[index] + " · " + ABILITIES[index]
		button.pressed.connect(_select_capsule.bind(index))
		queue.add_child(button)
	$HUD/Info/Title.text = level_name
	_show_enemies()
	_load_capsule(available[0])


func _select_capsule(index: int) -> void:
	if not won and not dragging and not capsule.flying:
		_load_capsule(index)


func _load_capsule(index: int) -> void:
	if is_instance_valid(capsule):
		capsule.queue_free()
	selected = index
	capsule = CAPSULE_SCENE.instantiate()
	capsule.kind = index
	capsule.position = rest
	capsule.get_node("Sprite2D").texture = capsule_textures[index]
	add_child(capsule)
	camera.position = Vector2(480, 270)
	for slot in range(NAMES.size()):
		var button: TextureButton = queue.get_child(slot)
		button.visible = slot in available and slot != selected
		button.disabled = false
	$QueueLabel.visible = available.size() > 1
	hint.text = "%s · потяни и отпусти. Пробел в полёте: %s." % [NAMES[index], ABILITIES[index]]


func _input(event: InputEvent) -> void:
	if won or not dragging or not event is InputEventMouse:
		return
	var pointer := _world_position(event)
	if event is InputEventMouseMotion:
		_aim(pointer)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_aim(pointer)
		dragging = false
		_launch()


func _unhandled_input(event: InputEvent) -> void:
	if won or not is_instance_valid(capsule):
		return
	if capsule.flying:
		if event is InputEventKey and not shot_timer.is_stopped() and event.physical_keycode == KEY_SPACE and event.pressed and not event.echo and not capsule.used:
			capsule.activate()
			shot_timer.start()
			hint.text = "%s · способность использована." % NAMES[selected]
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		dragging = _world_position(event).distance_to(capsule.position) <= 25.0


func _world_position(event: InputEventMouse) -> Vector2:
	return get_canvas_transform().affine_inverse() * event.position


func _aim(pointer: Vector2) -> void:
	capsule.position = rest + (pointer - rest).limit_length(MAX_PULL)
	capsule.position.y = minf(capsule.position.y, GROUND_Y - 20.0)
	band.set_point_position(1, capsule.position)
	var dots := $Trajectory as Node2D
	var velocity := (rest - capsule.position) * Capsule.SPEED
	for index in range(dots.get_child_count()):
		var time := 0.06 * (index + 1)
		var dot: Polygon2D = dots.get_child(index)
		dot.position = capsule.position + velocity * time + Vector2.DOWN * gravity * time * time / 2.0
		dot.visible = dot.position.y < GROUND_Y - 19.0
	dots.visible = capsule.position.distance_to(rest) >= 5.0


func _launch() -> void:
	$Trajectory.hide()
	band.set_point_position(1, rest)
	var velocity := (rest - capsule.position) * Capsule.SPEED
	if capsule.position.distance_to(rest) < 5.0:
		capsule.position = rest
		return
	available.erase(selected)
	for button in queue.get_children():
		button.disabled = true
	Engine.time_scale = normal_time_scale * flight_time_scale
	capsule.launch(velocity)
	shot_timer.start()


func _physics_process(_delta: float) -> void:
	if is_instance_valid(capsule) and capsule.flying:
		camera.position.x = capsule.position.x
		camera.position.y = minf(capsule.position.y, 270.0)


func _on_shot_timeout() -> void:
	Engine.time_scale = normal_time_scale
	if won:
		return
	if available.is_empty():
		hint.text = "Капсулы закончились. Нажми «Заново»."
		return
	_load_capsule(available[0])


func _on_enemy_defeated() -> void:
	enemies -= 1
	_show_enemies()
	if enemies > 0:
		return
	won = true
	shot_timer.stop()
	var reward := Progress.earn(level_number, available.size())
	status.text = "Победа  ·  +%d XP" % reward if reward > 0 else "Победа"
	hint.text = "Открывается следующий уровень…" if level_number < Progress.LEVEL_COUNT else "Возвращаемся на карту…"
	await get_tree().create_timer(1.6, true, false, true).timeout
	if level_number < Progress.LEVEL_COUNT:
		get_tree().change_scene_to_file("res://scenes/level_%d.tscn" % (level_number + 1))
	else:
		_on_menu_pressed()


func _show_enemies() -> void:
	status.text = "Роботов осталось: %d" % enemies


func _on_retry_pressed() -> void:
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _exit_tree() -> void:
	Engine.time_scale = normal_time_scale
