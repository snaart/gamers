extends Node2D

var player_score = 0
var enemy_score = 0
const MAX_SCORE = 5

@onready var ball = $Ball
@onready var player_label = $UI/PlayerScoreLabel
@onready var enemy_label = $UI/EnemyScoreLabel
@onready var game_over_label = $UI/GameOverLabel

func _ready():
	# Если игрок выбрал фон в меню — устанавливаем его
	if Global.selected_background != null:
		$TextureRect.texture = Global.selected_background

	# Соединяем сигналы от зон голов
	$GoalLeft.body_entered.connect(_on_goal_left)
	$GoalRight.body_entered.connect(_on_goal_right)

func _on_goal_left(body):
	if body.name == "Ball":
		enemy_score += 1
		enemy_label.text = str(enemy_score)
		check_win()

func _on_goal_right(body):
	if body.name == "Ball":
		player_score += 1
		player_label.text = str(player_score)
		check_win()

func check_win():
	if player_score >= MAX_SCORE:
		if Global.is_pvp:
			end_game("PLAYER 1 WON!")
		else:
			end_game("YOU WIN!")
	elif enemy_score >= MAX_SCORE:
		if Global.is_pvp:
			end_game("PLAYER 2 WON!")
		else:
			end_game("YOU LOST!")
	else:
		ball.reset_ball()

func end_game(message):
	ball.queue_free() # Удаляем мяч
	game_over_label.text = message
	game_over_label.show()
	
	# Ждем 3 секунды и возвращаемся в меню
	await get_tree().create_timer(3.0).timeout
	get_tree().change_scene_to_file("res://Menu.tscn")
