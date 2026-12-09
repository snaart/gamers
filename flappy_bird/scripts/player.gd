class_name Player
extends CharacterBody2D

signal hit_ground

enum State { IDLE, FLYING, CRASHED, DOWN, AUTOPILOT }

@export var gravity: float = 1500.0
@export var flap_strength: float = 470.0
@export var max_fall_speed: float = 760.0
@export var top_limit: float = 24.0
@export var ground_y: float = 640.0
@export var half_height: float = 16.0

var state: State = State.IDLE

var _idle_time: float = 0.0
@onready var _start_y: float = position.y
@onready var _sprite: Sprite2D = $Sprite
@onready var _explosion: CPUParticles2D = $Explosion
@onready var _debris: CPUParticles2D = $Debris
@onready var _fire: CPUParticles2D = $Fire
@onready var _smoke: CPUParticles2D = $Smoke


func _physics_process(delta: float) -> void:
	match state:
		State.IDLE:
			_idle_time += delta
			position.y = _start_y + sin(_idle_time * 3.5) * 8.0
			rotation = sin(_idle_time * 3.5 + 1.2) * deg_to_rad(3.0)
		State.FLYING, State.CRASHED:
			_apply_gravity(delta)


func start() -> void:
	state = State.FLYING
	flap()


func flap() -> void:
	if state != State.FLYING:
		return
	velocity.y = -flap_strength


func crash() -> void:
	if state != State.FLYING:
		return
	state = State.CRASHED
	velocity.y = maxf(velocity.y, 0.0)
	_explode()


func fly_away() -> void:
	state = State.AUTOPILOT
	velocity = Vector2.ZERO
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "rotation", deg_to_rad(-16.0), 0.4)
	tween.tween_property(self, "position", Vector2(position.x + 1100.0, position.y - 260.0), 2.2) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func _explode() -> void:
	_explosion.restart()
	_debris.restart()
	_fire.emitting = true
	_smoke.emitting = true
	_sprite.modulate = Color(1.0, 0.6, 0.4)
	create_tween().tween_property(_sprite, "modulate", Color(0.32, 0.3, 0.3), 0.6)


func _apply_gravity(delta: float) -> void:
	velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	position.y += velocity.y * delta

	if position.y < top_limit:
		position.y = top_limit
		velocity.y = maxf(velocity.y, 0.0)

	var min_angle := deg_to_rad(-22.0)
	var max_angle := deg_to_rad(70.0)
	var target := clampf(remap(velocity.y, -flap_strength, max_fall_speed, min_angle, max_angle), min_angle, max_angle)
	var turn_speed := 12.0 if velocity.y < 0.0 else 4.0
	rotation = lerp_angle(rotation, target, minf(1.0, turn_speed * delta))

	if position.y + half_height >= ground_y:
		position.y = ground_y - half_height
		velocity = Vector2.ZERO
		var was_flying := state == State.FLYING
		state = State.DOWN
		if was_flying:
			_explode()
		else:
			_explosion.restart()
		_fire.emission_rect_extents = Vector2(40, 4)
		hit_ground.emit()
