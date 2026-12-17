extends Area2D

const RISE_HEIGHT := 66.0

var movement: Tween

@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	var hidden_y := position.y
	movement = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_loops()
	movement.tween_interval(2.0)
	movement.tween_property(self, "position:y", hidden_y - RISE_HEIGHT, 0.6)
	movement.tween_callback(sprite.play.bind("bite"))
	movement.tween_interval(1.4)
	movement.tween_callback(sprite.stop)
	movement.tween_property(self, "position:y", hidden_y, 0.55)

func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.has_method("touch_plant"):
			body.touch_plant(self)
			return

func defeat() -> void:
	movement.kill()
	set_physics_process(false)
	sprite.stop()
	var fade := create_tween()
	fade.tween_property(sprite, "modulate:a", 0.0, 0.25)
	fade.tween_callback(queue_free)
