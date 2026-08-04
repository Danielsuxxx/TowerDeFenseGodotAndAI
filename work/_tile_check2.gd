extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame
	var board: TileMapLayer = main.get_node("World/TileBoard")
	var src: TileSetAtlasSource = board.tile_set.get_source(0)
	var tex: Texture2D = src.texture
	print("TILECHECK2: texture=", tex, " size=", tex.get_size() if tex != null else Vector2.ZERO)
	var direct: Texture2D = load("res://assets/generated/runtime/atlas/terrain_tiles.png")
	print("TILECHECK2: direct load=", direct, " size=", direct.get_size() if direct != null else Vector2.ZERO)
	quit(0)
