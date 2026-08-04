extends SceneTree

func _init() -> void:
	var t: Texture2D = load("res://assets/generated/runtime/portraits/sailor_portrait.png")
	print("TEXCHECK: ", t, " size=", t.get_size() if t != null else Vector2.ZERO)
	var img := Image.load_from_file("res://assets/generated/runtime/portraits/sailor_portrait.png")
	print("TEXCHECK: direct image=", img != null, " size=", img.get_size() if img != null else Vector2i.ZERO)
	quit(0)
