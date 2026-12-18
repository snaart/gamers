extends StaticBody2D

const PICKUP = preload("res://scenes/pickup.tscn")
@export_enum("empty", "potion", "iron_sword", "axe", "bow", "longbow", "relic") var loot = "empty"
var opened = false

func hit(_amount):
	if opened:
		return
	opened = true
	remove_from_group("targets")
	$Sprite2D.texture = preload("res://assets/chest_open.svg")
	if loot == "empty":
		get_tree().current_scene.message("Сундук пуст")
	else:
		call_deferred("drop_loot")

func drop_loot():
	var item = PICKUP.instantiate()
	item.item = loot
	item.position = position + Vector2(0, 15)
	get_parent().add_child(item)
