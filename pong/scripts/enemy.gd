extends CharacterBody2D

const SPEED = 400.0
var ball : Node2D
var fixed_x: float

# Параметры сложности
var bot_speed: float = SPEED
var deadzone: float = 10.0
var only_track_incoming: bool = false

func _ready():
	fixed_x = global_position.x
	
	if not Global.is_pvp:
		ball = get_parent().get_node_or_null("Ball")
		
		# Настраиваем параметры под выбранную сложность
		match Global.difficulty:
			"easy":
				bot_speed = SPEED * 0.45         # Медленный
				deadzone = 35.0                 # Большая погрешность
				only_track_incoming = true      # Следит, только если мяч летит к нему
			"medium":
				bot_speed = SPEED * 0.72         # Средняя скорость
				deadzone = 18.0                 # Средняя погрешность
				only_track_incoming = false
			"hard":
				bot_speed = SPEED * 0.95         # Почти максимальная скорость
				deadzone = 5.0                  # Минимальная погрешность
				only_track_incoming = false

func _physics_process(_delta):
	velocity.x = 0
	
	if Global.is_pvp:
		# Управление для 2-го игрока
		var direction = Input.get_axis("p2_up", "p2_down")
		velocity.y = direction * SPEED
	else:
		# Логика бота
		if ball:
			# На легком уровне: если мяч летит влево (к игроку), бот стоит на месте
			if only_track_incoming and ball.velocity.x < 0:
				velocity.y = 0
			else:
				# Движение с учетом зоны погрешности (deadzone)
				if ball.global_position.y > global_position.y + deadzone:
					velocity.y = bot_speed
				elif ball.global_position.y < global_position.y - deadzone:
					velocity.y = -bot_speed
				else:
					velocity.y = 0
					
	move_and_slide()
	global_position.x = fixed_x
