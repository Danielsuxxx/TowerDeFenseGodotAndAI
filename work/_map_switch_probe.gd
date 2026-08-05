extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	print("SWITCH_PROBE: calling _on_map_chosen(inner_harbor)")
	main._on_map_chosen("inner_harbor")
	for i in range(10):
		await process_frame
	var current := root.get_child(root.get_child_count() - 1)
	print("SWITCH_PROBE: after reload, root children=", root.get_child_count(), " last=", current.name)
	print("SWITCH_PROBE: no crash, reload completed")
	quit(0)
