class_name Hud
extends CanvasLayer

signal retry_requested
signal menu_requested

var pause_enabled: bool = false

@onready var _score: Label = $Score
@onready var _ready_screen: Control = $ReadyScreen
@onready var _goal: Label = %Goal
@onready var _pause_screen: Control = $PauseScreen
@onready var _result_screen: Control = $ResultScreen
@onready var _result_panel: Control = %ResultPanel
@onready var _result_title: Label = %ResultTitle
@onready var _result_score: Label = %ResultScore
@onready var _result_best: Label = %ResultBest
@onready var _new_best: Label = %NewBest
@onready var _retry: Button = %RetryButton
@onready var _flash: ColorRect = $Flash


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pause_screen.hide()
	_result_screen.hide()
	_score.hide()
	_flash.modulate.a = 0.0
	_goal.text = "PASS %d TOWERS TO WIN" % GameData.WIN_SCORE
	%PauseButton.pressed.connect(toggle_pause)
	%ResumeButton.pressed.connect(toggle_pause)
	%PauseMenuButton.pressed.connect(_on_menu_pressed)
	_retry.pressed.connect(func() -> void: retry_requested.emit())
	%MenuButton.pressed.connect(_on_menu_pressed)
	%PauseButton.hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and pause_enabled:
		toggle_pause()
		get_viewport().set_input_as_handled()


func show_playing() -> void:
	_ready_screen.hide()
	_score.show()
	%PauseButton.show()
	pause_enabled = true


func set_score(value: int) -> void:
	_score.text = str(value)
	_score.pivot_offset = _score.size / 2.0
	_score.scale = Vector2(1.25, 1.25)
	create_tween().tween_property(_score, "scale", Vector2.ONE, 0.15)


func flash() -> void:
	_flash.modulate.a = 0.45
	create_tween().tween_property(_flash, "modulate:a", 0.0, 0.3)


func show_result(won: bool, score: int, best: int, new_record: bool) -> void:
	pause_enabled = false
	%PauseButton.hide()
	_score.hide()
	_result_title.text = "YOU WIN!" if won else "GAME OVER"
	_result_score.text = str(score)
	_result_best.text = str(best)
	_new_best.visible = new_record
	_result_panel.modulate.a = 0.0
	_result_screen.show()
	_retry.grab_focus()
	await get_tree().process_frame
	var target_y := _result_panel.position.y
	_result_panel.position.y = target_y + 60.0
	var tween := create_tween().set_parallel()
	tween.tween_property(_result_panel, "modulate:a", 1.0, 0.3)
	tween.tween_property(_result_panel, "position:y", target_y, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func toggle_pause() -> void:
	var tree := get_tree()
	tree.paused = not tree.paused
	_pause_screen.visible = tree.paused
	if tree.paused:
		%ResumeButton.grab_focus()


func _on_menu_pressed() -> void:
	get_tree().paused = false
	menu_requested.emit()
