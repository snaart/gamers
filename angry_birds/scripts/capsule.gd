extends RigidBody2D

enum Kind { LASER, DASH, DIVE }

const SPEED := 11.0
const LASER_RADIUS := 145.0
const WAVE_RADIUS := 105.0
const STONE_LAYER := 2

var kind := 0
var used := false
var diving := false
var dashing := false
var flying := false


func launch(velocity: Vector2) -> void:
	freeze = false
	flying = true
	linear_velocity = velocity


func activate() -> void:
	if not flying or used:
		return
	used = true
	match kind:
		Kind.LASER:
			var momentum := linear_velocity
			freeze = true
			_pulse.call_deferred(LASER_RADIUS, 2, Color("#f8f6ac"), true)
			await get_tree().create_timer(0.42).timeout
			freeze = false
			linear_velocity = momentum * 0.7
		Kind.DASH:
			var direction := Vector2(-1, -0.07) if linear_velocity.x < 0 else Vector2(1, -0.07)
			dashing = true
			linear_velocity = direction * 1320.0
			var trail := Line2D.new()
			trail.points = PackedVector2Array([Vector2.ZERO, -direction * 54.0])
			trail.width = 8.0
			trail.default_color = Color("#9ffff1")
			trail.z_index = -1
			add_child(trail)
			var fade := trail.create_tween()
			fade.tween_property(trail, "modulate:a", 0.0, 0.28)
			fade.tween_callback(trail.queue_free)
		Kind.DIVE:
			diving = true
			linear_velocity = Vector2(linear_velocity.x * 0.25, 1150.0)


func _on_body_entered(_body: Node) -> void:
	if dashing:
		dashing = false
		set_deferred("linear_velocity", linear_velocity * 0.38)
	if diving:
		diving = false
		_pulse.call_deferred(WAVE_RADIUS, 2, Color("#ffc18c"), false)


func _pulse(radius: float, amount: int, glow: Color, lasers: bool) -> void:
	var effect := Node2D.new()
	get_parent().add_child(effect)
	effect.global_position = global_position
	effect.z_index = 5
	var ring := Line2D.new()
	ring.width = 3.0
	ring.default_color = glow
	ring.closed = true
	ring.antialiased = true
	for index in range(40):
		ring.add_point(Vector2.from_angle(TAU * index / 40.0) * radius)
	effect.add_child(ring)
	for target in get_tree().get_nodes_in_group("targets"):
		var direction: Vector2 = target.global_position - global_position
		if direction.length() <= radius:
			if lasers:
				var hit := _laser_endpoint(direction)
				if not hit.is_empty():
					if hit.collider != target:
						continue
					direction = hit.position - global_position
				_beam(effect, direction, glow, 5.0)
			target.damage(amount)
	if lasers:
		for index in range(16):
			var direction := Vector2.from_angle(TAU * index / 16.0) * radius
			var hit := _laser_endpoint(direction)
			var endpoint: Vector2 = hit.position - global_position if not hit.is_empty() else direction
			_beam(effect, endpoint, glow, 2.0)
	var fade := effect.create_tween()
	fade.tween_property(effect, "modulate:a", 0.0, 0.42)
	fade.tween_callback(effect.queue_free)


func _laser_endpoint(direction: Vector2) -> Dictionary:
	var ray := PhysicsRayQueryParameters2D.create(global_position, global_position + direction, STONE_LAYER)
	return get_world_2d().direct_space_state.intersect_ray(ray)


func _beam(effect: Node2D, endpoint: Vector2, glow: Color, width: float) -> void:
	var beam := Line2D.new()
	beam.points = PackedVector2Array([Vector2.ZERO, endpoint])
	beam.default_color = glow
	beam.width = width
	beam.antialiased = true
	effect.add_child(beam)
