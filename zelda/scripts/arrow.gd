extends Area2D

var direction = Vector2.RIGHT
var life = 0.9
var damage = 1
var spent = false

func _physics_process(delta):
	rotation = direction.angle()
	position += direction * 200 * delta
	life -= delta
	if life <= 0:
		queue_free()

func _on_body_entered(body):
	if spent:
		return
	spent = true
	if body.is_in_group("targets"):
		body.hit(damage)
	queue_free()
