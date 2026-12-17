extends Control


func _ready() -> void:
	$Header/XP.text = "%d XP   ·   Пройдено %d из %d" % [Progress.xp, Progress.completed, Progress.LEVEL_COUNT]
	for index in range(Progress.LEVEL_COUNT):
		var number := index + 1
		var marker: Button = $Markers.get_child(index)
		marker.pressed.connect(_play.bind(number))
		marker.disabled = number > Progress.completed + 1
		if number <= Progress.completed:
			marker.text += "\nПройдено"
		elif marker.disabled:
			marker.text += "\nЗакрыто"
		else:
			marker.text += "\nВ путь →"


func _play(level: int) -> void:
	get_tree().change_scene_to_file("res://scenes/level_%d.tscn" % level)


func _on_exit_pressed() -> void:
	get_tree().quit()
