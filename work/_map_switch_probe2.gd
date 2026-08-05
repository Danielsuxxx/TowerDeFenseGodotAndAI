extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	await process_frame
	print("SWITCH2: current_scene set, calling _on_map_chosen(inner_harbor)")
	main._on_map_chosen("inner_harbor")
	for i in range(12):
		await process_frame
	var current = current_scene
	print("SWITCH2: after reload current=", current.name if current != null else "null")
	if current != null:
		print("SWITCH2: map=", current.get("ENEMY_ROUTES") != null)
	print("SWITCH2: PASS no crash")
	quit(0)
