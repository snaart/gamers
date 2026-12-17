extends CharacterBody2D

const SPEED = 400.0
var fixed_x: float # Переменная для фиксации по горизонтали

func _ready():
	fixed_x = global_position.x

func _physics_process(_delta):
	var direction = Input.get_axis("move_up", "move_down")
	
	velocity.y = direction * SPEED
	velocity.x = 0
	
	move_and_slide()

	global_position.x = fixed_x
