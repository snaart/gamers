extends CharacterBody2D

var initial_speed: float = 400.0
var max_speed: float = 1100.0       # Потолок скорости, чтобы мяч не проходил сквозь коллизии
var current_speed: float = initial_speed
var start_pos: Vector2 = Vector2(576, 324)

func _ready():
	$AnimatedSprite2D.play()
	reset_ball()

func reset_ball():
	global_position = start_pos
	current_speed = initial_speed
	
	var random_dir = [-1, 1].pick_random()
	var random_angle = randf_range(0.25, 0.5) * [-1, 1].pick_random()
	velocity = Vector2(random_dir, random_angle).normalized() * current_speed

func _physics_process(delta):
	var collision = move_and_collide(velocity * delta)
	
	if collision:
		# 1. Стандартный отскок от поверхности
		velocity = velocity.bounce(collision.get_normal())
		
		var collider = collision.get_collider()
		
		# 2. Проверяем, ударились ли мы о ракетку (Игрока или Врага)
		if collider.name in ["Player", "Enemy"]:
			var paddle_vy = collider.velocity.y # Скорость ракетки по вертикали
			
			# Проверяем: двигалась ли ракетка в момент соприкосновения?
			if abs(paddle_vy) > 20.0:
				# --- УДАР С РАЗГОНА («ХЛЁСТКИЙ УДАР») ---
				# Добавляем импульс по оси Y в сторону движения ракетки (подкрутка угла)
				velocity.y += paddle_vy * 0.6
				
				# Резкое ускорение на +15%
				current_speed = min(current_speed * 1.15, max_speed)
			else:
				# --- СТАТИЧНЫЙ УДАР (ПРОСТО ПОДСТАВИЛИ) ---
				# Обычное легкое ускорение на +5%
				current_speed = min(current_speed * 1.05, max_speed)
			
			# 3. Защита: следим, чтобы угол не стал СЛИШКОМ крутым (почти 90 градусов)
			# Горизонтальная скорость X всегда должна составлять хотя бы 35% от общей
			var min_x_speed = current_speed * 0.35
			if abs(velocity.x) < min_x_speed:
				velocity.x = sign(velocity.x) * min_x_speed
			
			# 4. Нормализуем направление и применяем новую скорость
			velocity = velocity.normalized() * current_speed
