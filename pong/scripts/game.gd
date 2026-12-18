extends Node2D

enum State { SERVE, PLAYING, PAUSED, FINISHED }
const MAX_SCORE = 5
var player_score = 0
var enemy_score = 0
var state = State.SERVE
var previous_state = State.SERVE
var countdown = 3.0

@onready var ball = $Ball
@onready var player = $Player
@onready var enemy = $Enemy
@onready var player_label = $UI/PlayerScoreLabel
@onready var enemy_label = $UI/EnemyScoreLabel
@onready var countdown_label = $UI/CountdownLabel
@onready var result = $UI/ResultMenu

func _ready():
	if Global.selected_background != null:
		$TextureRect.texture = Global.selected_background
	$GoalLeft.body_entered.connect(_on_goal_left)
	$GoalRight.body_entered.connect(_on_goal_right)
	$UI/ResultMenu/VBoxContainer/RematchButton.pressed.connect(restart)
	$UI/ResultMenu/VBoxContainer/MenuButton.pressed.connect(go_to_menu)
	$UI/ControlsLabel.text = "W / S      |      UP / DOWN      |      ESC: PAUSE" if Global.is_pvp else "W / S    |    ESC: PAUSE"
	start_round()

func start_round():
	state = State.SERVE
	countdown = 3.0
	ball.reset_ball($ServePoint.global_position)
	player.reset_paddle()
	enemy.reset_paddle()
	player.set_physics_process(false)
	enemy.set_physics_process(false)
	countdown_label.show()
	countdown_label.text = "3"

func _process(delta):
	if state != State.SERVE:
		return
	countdown -= delta
	countdown_label.text = str(ceili(countdown))
	if countdown <= 0.0:
		countdown_label.hide()
		state = State.PLAYING
		player.set_physics_process(true)
		enemy.set_physics_process(true)
		ball.serve()

func _on_goal_left(body):
	if state == State.PLAYING and body == ball:
		enemy_score += 1
		enemy_label.text = str(enemy_score)
		check_win()

func _on_goal_right(body):
	if state == State.PLAYING and body == ball:
		player_score += 1
		player_label.text = str(player_score)
		check_win()

func check_win():
	ball.active = false
	state = State.SERVE
	if player_score >= MAX_SCORE:
		end_game("PLAYER 1 WON!" if Global.is_pvp else "YOU WIN!")
	elif enemy_score >= MAX_SCORE:
		end_game("PLAYER 2 WON!" if Global.is_pvp else "YOU LOST!")
	else:
		start_round.call_deferred()

func end_game(message):
	state = State.FINISHED
	ball.hide()
	player.set_physics_process(false)
	enemy.set_physics_process(false)
	result.get_node("VBoxContainer/Title").text = message
	result.show()

func toggle_pause():
	if state == State.FINISHED:
		return
	if state == State.PAUSED:
		state = previous_state
		get_tree().paused = false
	else:
		previous_state = state
		state = State.PAUSED
		get_tree().paused = true
	$UI/PauseMenu.visible = state == State.PAUSED

func restart():
	get_tree().paused = false
	get_tree().reload_current_scene()

func go_to_menu():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
