extends Node2D

enum State { READY, PLAYING, OVER }

const PAIR_SCENE := preload("res://scenes/skyscraper_pair.tscn")
const MENU_SCENE := "res://scenes/main_menu.tscn"

@export var scroll_speed: float = 220.0
@export var pair_spacing: float = 330.0
@export var gap_start: float = 190.0
@export var gap_min: float = 160.0
@export var edge_margin: float = 80.0
@export var max_gap_shift: float = 170.0

var state: State = State.READY
var score: int = 0

var _distance_to_next_pair: float = 0.0
var _last_gap_y: float = 320.0
var _result_shown: bool = false

@onready var background: Background = $Background
@onready var player: Player = $Player
@onready var obstacles: Node2D = $Obstacles
@onready var hud: Hud = $HUD


func _ready() -> void:
	randomize()
	background.front_speed = scroll_speed
	background.scrolling = true
	player.ground_y = Background.TOP_Y
	player.hit_ground.connect(_on_player_hit_ground)
	hud.retry_requested.connect(_restart)
	hud.menu_requested.connect(_to_menu)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("flap"):
		return
	match state:
		State.READY:
			_start_game()
		State.PLAYING:
			player.flap()
		State.OVER:
			if _result_shown:
				_restart()


func _physics_process(delta: float) -> void:
	if state != State.PLAYING:
		return
	_distance_to_next_pair -= scroll_speed * delta
	if _distance_to_next_pair <= 0.0:
		_spawn_pair()
		_distance_to_next_pair += pair_spacing


func _start_game() -> void:
	state = State.PLAYING
	score = 0
	hud.set_score(score)
	hud.show_playing()
	_distance_to_next_pair = 0.0
	player.start()


func _spawn_pair() -> void:
	var gap := maxf(gap_min, gap_start - score * 1.5)
	var min_y := edge_margin + gap / 2.0
	var max_y := Background.TOP_Y - edge_margin - gap / 2.0
	var y := clampf(_last_gap_y + randf_range(-max_gap_shift, max_gap_shift), min_y, max_y)
	_last_gap_y = y

	var pair: SkyscraperPair = PAIR_SCENE.instantiate()
	pair.position.x = get_viewport_rect().size.x + SkyscraperPair.HALF_WIDTH + 10.0
	obstacles.add_child(pair)
	pair.setup(y, gap, scroll_speed, player.position.x)
	pair.hit.connect(_on_pair_hit)
	pair.passed.connect(_on_pair_passed)


func _set_world_moving(enabled: bool) -> void:
	background.scrolling = enabled
	for pair: SkyscraperPair in obstacles.get_children():
		pair.moving = enabled


func _lose() -> void:
	if state != State.PLAYING:
		return
	state = State.OVER
	hud.pause_enabled = false
	hud.flash()
	_shake()
	_set_world_moving(false)


func _shake() -> void:
	var tween := create_tween()
	for i in 8:
		var strength := 14.0 * (1.0 - i / 8.0)
		tween.tween_property(self, "position", Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), 0.04)
	tween.tween_property(self, "position", Vector2.ZERO, 0.04)


func _win() -> void:
	state = State.OVER
	hud.pause_enabled = false
	player.fly_away()
	await get_tree().create_timer(1.8).timeout
	_show_result(true)


func _show_result(won: bool) -> void:
	if _result_shown:
		return
	_result_shown = true
	var new_record := GameData.submit_score(score)
	hud.show_result(won, score, GameData.best_score, new_record)


func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)


func _on_pair_passed() -> void:
	if state != State.PLAYING:
		return
	score += 1
	hud.set_score(score)
	if score >= GameData.WIN_SCORE:
		_win()


func _on_pair_hit() -> void:
	if state != State.PLAYING:
		return
	player.crash()
	_lose()


func _on_player_hit_ground() -> void:
	_lose()
	await get_tree().create_timer(0.6).timeout
	_show_result(false)
