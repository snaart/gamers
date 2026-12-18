extends CharacterBody2D

@export var speed = 35
@export var health = 2
@export var damage = 1

func _ready():
	$AnimatedSprite2D.play("walk")
	update_hp()

func _physics_process(_delta):
	var player = get_tree().get_first_node_in_group("player")
	var offset = player.global_position - global_position
	velocity = Vector2.ZERO
	if offset.length() < 130:
		velocity = offset.normalized() * speed
	move_and_slide()
	$AnimatedSprite2D.flip_h = velocity.x < 0
	if offset.length() < 18:
		player.hit(damage)

func update_hp():
	$HP.text = str(health) + " HP"

func hit(amount):
	if health <= 0:
		return
	health = maxi(0, health - amount)
	update_hp()
	if health == 0:
		remove_from_group("targets")
		set_physics_process(false)
		$CollisionShape2D.set_deferred("disabled", true)
		$HP.hide()
		$AnimatedSprite2D.play("death")
		await $AnimatedSprite2D.animation_finished
		if name == "Guardian":
			get_tree().current_scene.victory()
		queue_free()
