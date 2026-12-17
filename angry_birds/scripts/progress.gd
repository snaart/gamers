extends Node

const SAVE_PATH := "user://progress.cfg"
const LEVEL_COUNT := 8

var completed := 0
var xp := 0


func _ready() -> void:
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		completed = int(save.get_value("campaign", "completed", 0))
		xp = int(save.get_value("campaign", "xp", 0))


func earn(level: int, unused_capsules: int) -> int:
	if level <= completed:
		return 0
	var reward := 100 + 25 * unused_capsules
	completed = level
	xp += reward
	var save := ConfigFile.new()
	save.set_value("campaign", "completed", completed)
	save.set_value("campaign", "xp", xp)
	if save.save(SAVE_PATH) != OK:
		push_warning("Не удалось сохранить прогресс архипелага.")
	return reward
