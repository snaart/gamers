extends Area2D

var item = ""
var collected = false

func _ready():
	$Sprite2D.texture = load("res://assets/" + item + ".svg")

func _on_body_entered(body):
	if collected:
		return
	collected = true
	body.collect(item)
	var names = {"potion": "Зелье: +3 HP", "iron_sword": "Стальной меч: 2 урона",
		"axe": "Топор: 3 урона", "bow": "Охотничий лук: 2 урона",
		"longbow": "Длинный лук: 3 урона", "relic": "Найдена реликвия!"}
	get_tree().current_scene.message(names[item])
	queue_free()
