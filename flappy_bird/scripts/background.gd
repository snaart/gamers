class_name Background
extends Node2D

const TOP_Y := 640.0

@export var front_speed: float = 220.0
@export var scrolling: bool = true:
	set(value):
		scrolling = value
		if is_node_ready():
			_apply()

@onready var _clouds: Parallax2D = $Clouds
@onready var _city: Parallax2D = $City
@onready var _houses: Parallax2D = $Houses


func _ready() -> void:
	_apply()


func _apply() -> void:
	var k := 1.0 if scrolling else 0.0
	_clouds.autoscroll.x = -18.0 * k
	_city.autoscroll.x = -45.0 * k
	_houses.autoscroll.x = -front_speed * k
