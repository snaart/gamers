extends RigidBody2D


const SPEED := 11.0

var kind := 0
var flying := false


func launch(velocity: Vector2) -> void:
	freeze = false
	flying = true
	linear_velocity = velocity


func _on_body_entered(_body: Node) -> void:
	pass
