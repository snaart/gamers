extends RigidBody2D

signal defeated

@export var enemy := false
@export var durability := 2
@export var impact_threshold := 140.0
@export var cracked_texture: Texture2D

@onready var health := durability

func _ready() -> void:
	add_to_group("targets")


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var strongest := 0.0
	for contact in range(state.get_contact_count()):
		strongest = maxf(strongest, state.get_contact_impulse(contact).length())
	if strongest >= impact_threshold:
		damage.call_deferred(2 if strongest > impact_threshold * 2.75 else 1)


func damage(amount: int) -> void:
	if health <= 0:
		return
	health -= amount
	if health > 0:
		$Sprite2D.texture = cracked_texture
		return
	if enemy:
		defeated.emit()
	queue_free()
