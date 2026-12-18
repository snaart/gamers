extends CharacterBody2D

var initial_speed = 400.0
var speed_multiplier = 1.05
var current_speed = initial_speed
var start_pos = Vector2(576, 324)

func _ready():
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
		velocity = velocity.bounce(collision.get_normal())
		if collision.get_collider().name in ["Player", "Enemy"]:
			velocity *= speed_multiplier
