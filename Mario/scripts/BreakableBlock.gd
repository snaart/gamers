extends StaticBody2D

@export_enum("none", "mushroom", "star") var bonus_kind := "none"
@export var breakable := true
var used := false
var is_bumping := false
var destroyed := false
var pieces: Array[Sprite2D] = []
var piece_speeds: Array[Vector2] = []
var piece_time := 0.0

func _ready() -> void:
	if not breakable:
		remove_from_group("breakable_blocks")
		$Sprite.texture = load("res://assets/stone.svg")
		$CollisionShape2D.one_way_collision = true
	elif bonus_kind != "none":
		$Sprite.texture = load("res://assets/question_block.svg")

func break_block() -> void:
	if is_bumping:
		return
	is_bumping = true
	var start_y := position.y
	var tween := create_tween()
	tween.tween_property(self, "position:y", start_y - 12.0, 0.08)
	tween.tween_property(self, "position:y", start_y, 0.12)
	tween.tween_callback(finish_bump)
	if used or bonus_kind == "none":
		return
	used = true
	show_bonus()

func finish_bump() -> void:
	is_bumping = false

func show_bonus() -> void:
	var bonus = preload("res://scenes/PowerUp.tscn").instantiate()
	bonus.kind = bonus_kind
	get_parent().add_child(bonus)
	bonus.global_position = global_position
	var tween := bonus.create_tween()
	tween.tween_property(bonus, "global_position", global_position + Vector2(0, -42), 0.35)

func destroy_block() -> void:
	if destroyed:
		return
	destroyed = true
	$CollisionShape2D.set_deferred("disabled", true)
	collision_layer = 0
	$Sprite.hide()
	for i in range(4):
		var piece := Sprite2D.new()
		piece.texture = $Sprite.texture
		piece.region_enabled = true
		piece.region_rect = Rect2((i % 2) * 20, int(i / 2) * 20, 20, 20)
		piece.position = Vector2((i % 2) * 20 - 10, int(i / 2) * 20 - 10)
		add_child(piece)
		pieces.append(piece)
		var speed_x = -100.0
		if i % 2 == 1:
			speed_x = 100.0
		piece_speeds.append(Vector2(speed_x, -230.0 + int(i / 2) * 70.0))

func _process(delta: float) -> void:
	if not destroyed:
		return
	piece_time += delta
	for i in range(pieces.size()):
		piece_speeds[i].y += 700.0 * delta
		pieces[i].position += piece_speeds[i] * delta
		pieces[i].rotation += piece_speeds[i].x * 0.04 * delta
		pieces[i].modulate.a = maxf(0.0, 1.0 - piece_time)
	if piece_time >= 1.0:
		queue_free()
