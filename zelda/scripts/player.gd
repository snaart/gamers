extends CharacterBody2D

signal health_changed(value)
signal defeated

const ARROW = preload("res://scenes/arrow.tscn")
var health = 10
var sword_damage = 1
var bow_damage = 1
var weapon = "Меч"
var bow = "Лук"
var relics = 0
var direction = Vector2.RIGHT
var cooldown = 0.0
var immunity = 0.0

func _physics_process(delta):
	cooldown = maxf(0, cooldown - delta)
	immunity = maxf(0, immunity - delta)
	var input = Input.get_vector("left", "right", "up", "down")
	var speed = 80
	if Input.is_action_pressed("run"):
		speed = 140
	velocity = input * speed
	move_and_slide()
	if input != Vector2.ZERO:
		direction = input
		$AnimatedSprite2D.play("walk")
		$AnimatedSprite2D.flip_h = direction.x < 0
	else:
		$AnimatedSprite2D.play("idle")
	if cooldown <= 0.18:
		$Sword.hide()
	$Sword.rotation = direction.angle()
	if cooldown == 0:
		if Input.is_action_just_pressed("sword"):
			strike()
		elif Input.is_action_just_pressed("bow"):
			shoot()

func strike():
	cooldown = 0.35
	$Sword.show()
	for target in get_tree().get_nodes_in_group("targets"):
		var offset = target.global_position - global_position
		if offset.length() <= 26 and direction.dot(offset.normalized()) > 0.2:
			target.hit(sword_damage)

func shoot():
	cooldown = 0.25
	var arrow = ARROW.instantiate()
	arrow.direction = direction
	arrow.damage = bow_damage
	get_tree().current_scene.get_node("Room").add_child(arrow)
	arrow.global_position = global_position + direction * 11

func hit(amount):
	if immunity > 0 or health == 0:
		return
	immunity = 0.8
	health = maxi(0, health - amount)
	health_changed.emit(health)
	if health == 0:
		defeated.emit()

func heal():
	health = mini(10, health + 3)
	health_changed.emit(health)


func collect(item):
	match item:
		"iron_sword":
			if sword_damage < 2:
				sword_damage = 2
				weapon = "Стальной меч"
				$Sword/Sprite2D.texture = preload("res://assets/iron_sword.svg")
		"axe":
			sword_damage = 3
			weapon = "Топор"
			$Sword/Sprite2D.texture = preload("res://assets/axe.svg")
		"bow":
			if bow_damage < 2:
				bow_damage = 2
				bow = "Охотничий лук"
		"longbow":
			bow_damage = 3
			bow = "Длинный лук"
		"potion":
			heal()
		"relic":
			relics += 1
	get_tree().current_scene.update_hud()
