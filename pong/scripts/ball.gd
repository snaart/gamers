extends CharacterBody2D

const INITIAL_SPEED = 400.0
const MAX_SPEED = 1100.0
const MAX_ANGLE = deg_to_rad(65.0)
var current_speed = INITIAL_SPEED
var active = false
@onready var radius: float = $BallCollision.shape.radius

func reset_ball(start_pos: Vector2):
	global_position = start_pos
	current_speed = INITIAL_SPEED
	velocity = Vector2.ZERO
	active = false

func serve():
	var direction = [-1, 1].pick_random()
	var angle = randf_range(0.25, 0.5) * [-1, 1].pick_random()
	velocity = Vector2(direction, angle).normalized() * current_speed
	active = true

func _physics_process(delta):
	if not active:
		return
	var remaining = delta
	for i in range(4):
		var motion = velocity * remaining
		var collision = move_and_collide(motion)
		if not collision:
			break
		remaining *= collision.get_remainder().length() / motion.length()
		var collider = collision.get_collider()
		if collider.is_in_group("paddles"):
			hit_paddle(collider)
		else:
			velocity = velocity.bounce(collision.get_normal())
		if remaining < 0.0001:
			break

func hit_paddle(paddle):
	var offset = clampf((global_position.y - paddle.global_position.y) / paddle.half_height, -1.0, 1.0)
	var direction = -1.0 if paddle.is_right else 1.0
	var angle = offset * MAX_ANGLE + paddle.velocity.y / MAX_SPEED * 0.6
	angle = clampf(angle, -MAX_ANGLE, MAX_ANGLE)
	var multiplier = 1.15 if abs(paddle.velocity.y) > 20.0 else 1.05
	current_speed = minf(current_speed * multiplier, MAX_SPEED)
	velocity = Vector2(direction * cos(angle), sin(angle)) * current_speed
