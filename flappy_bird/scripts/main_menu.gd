extends Node2D

const GAME_SCENE := "res://scenes/game.tscn"

var _time: float = 0.0

@onready var _plane: Sprite2D = $Plane
@onready var _plane_base_y: float = _plane.position.y
@onready var _play: Button = %PlayButton
@onready var _quit: Button = %QuitButton


func _ready() -> void:
	%Best.text = "BEST  %d" % GameData.best_score
	%Goal.text = "PASS %d TOWERS TO WIN" % GameData.WIN_SCORE
	_play.pressed.connect(_on_play)
	_quit.pressed.connect(func() -> void: get_tree().quit())
	_quit.visible = OS.get_name() != "Web"
	_play.grab_focus()


func _process(delta: float) -> void:
	_time += delta
	_plane.position.y = _plane_base_y + sin(_time * 2.6) * 10.0
	_plane.rotation = sin(_time * 2.6 + 1.0) * deg_to_rad(4.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("flap"):
		_on_play()


func _on_play() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)
