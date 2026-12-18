extends StaticBody2D

func hit(_amount):
	remove_from_group("targets")
	queue_free()
