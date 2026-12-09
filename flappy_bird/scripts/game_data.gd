extends Node

const SAVE_PATH := "user://skyline_jet.cfg"
const WIN_SCORE := 30

var best_score: int = 0


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best_score = int(cfg.get_value("records", "best", 0))


func submit_score(score: int) -> bool:
	if score <= best_score:
		return false
	best_score = score
	var cfg := ConfigFile.new()
	cfg.set_value("records", "best", best_score)
	cfg.save(SAVE_PATH)
	return true
