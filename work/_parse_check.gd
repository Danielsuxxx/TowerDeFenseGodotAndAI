extends SceneTree

func _init() -> void:
	var s = load("res://scripts/main.gd")
	print("PARSE: ", s)
	quit(0)
