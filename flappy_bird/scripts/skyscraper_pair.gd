class_name SkyscraperPair
extends Node2D

signal hit
signal passed

const HALF_WIDTH := 46.0

var speed: float = 170.0
var moving: bool = true
var player_x: float = 0.0
var _scored: bool = false

@onready var _top: Area2D = $Top
@onready var _bottom: Area2D = $Bottom


func setup(gap_center_y: float, gap_size: float, move_speed: float, plane_x: float) -> void:
	position.y = gap_center_y
	speed = move_speed
	player_x = plane_x
	$Top.position.y = -gap_size / 2.0
	$Bottom.position.y = gap_size / 2.0


func _ready() -> void:
	_top.body_entered.connect(_on_body_entered)
	_bottom.body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if not moving:
		return
	position.x -= speed * delta
	if not _scored and position.x + HALF_WIDTH < player_x:
		_scored = true
		passed.emit()
	if position.x < -HALF_WIDTH * 3.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		hit.emit()
