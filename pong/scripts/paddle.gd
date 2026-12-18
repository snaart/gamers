extends CharacterBody2D

const SPEED = 400.0
@export var is_right = false
@onready var half_height: float = $PaddleCollision.shape.size.y / 2.0
@onready var sprite = $PaddleSprite
var ball: CharacterBody2D
var field_height: float
var start_pos: Vector2
var bot_speed = SPEED
var deadzone = 10.0
var reaction_time = 0.25
var reaction_left = 0.0
var target_y = 0.0

func _ready():
	start_pos = global_position
	field_height = get_viewport_rect().size.y
	ball = get_parent().get_node_or_null("Ball")
	if is_right:
		sprite.modulate = Color(1.0, 0.3, 1.0)
		match Global.difficulty:
			"easy":
				bot_speed = SPEED * 0.675
				deadzone = 22.0
				reaction_time = 0.22
			"medium":
				bot_speed = SPEED * 0.75
				deadzone = 16.0
				reaction_time = 0.21
			"hard":
				bot_speed = SPEED * 0.85
				deadzone = 9.0
				reaction_time = 0.12
	reset_paddle()

func reset_paddle():
	global_position = start_pos
	velocity = Vector2.ZERO
	target_y = field_height / 2.0
	reaction_left = 0.0

func _physics_process(delta):
	var direction = 0.0
	var speed = SPEED
	if not is_right:
		direction = Input.get_axis("move_up", "move_down")
	elif Global.is_pvp:
		direction = Input.get_axis("p2_up", "p2_down")
	else:
		direction = bot_direction(delta)
		speed = bot_speed
	var old_y = global_position.y
	global_position.y = clampf(old_y + direction * speed * delta, half_height, field_height - half_height)
	velocity.y = (global_position.y - old_y) / delta

func bot_direction(delta) -> float:
	reaction_left -= delta
	if reaction_left <= 0.0:
		reaction_left = reaction_time
		target_y = field_height / 2.0
		if ball and ball.active and ball.velocity.x > 0.0:
			target_y = ball.global_position.y
			if Global.difficulty != "easy":
				var contact_x = global_position.x - $PaddleCollision.shape.size.x / 2.0 - ball.radius
				var time = clampf((contact_x - ball.global_position.x) / ball.velocity.x, 0.0, 0.20 if Global.difficulty == "hard" else 0.13)
				var predicted_y = target_y + ball.velocity.y * time
				var radius: float = ball.radius
				target_y = radius + pingpong(predicted_y - radius, field_height - radius * 2.0)
			if Global.difficulty == "hard":
				var player_y = get_parent().get_node("Player").global_position.y
				target_y += -22.0 if player_y < field_height / 2.0 else 22.0
			target_y += randf_range(-deadzone, deadzone)
	if abs(target_y - global_position.y) > deadzone:
		return signf(target_y - global_position.y)
	return 0.0
