extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var board: TileMapLayer = main.get_node_or_null("World/TileBoard")
	if board == null:
		print("TILECHECK: TileBoard node missing")
		quit(1)
		return
	print("TILECHECK: tile_set=", board.tile_set != null, " cells=", board.get_used_cells().size(), " pos=", board.position, " visible=", board.visible)
	quit(0)
