extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var capture_path := ProjectSettings.globalize_path("res://work/runtime-captures/board-latest.png")
	var result: String = await main.capture_runtime_snapshot_to(capture_path, 2)
	assert(not String(result).is_empty())
	print("RUNTIME_BOARD_CAPTURE_PASS: %s" % result)
	quit(0)
