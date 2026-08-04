extends SceneTree

func _init() -> void:
	var t: Texture2D = load("res://assets/generated/runtime/portraits/sailor_portrait.png")
	var img := t.get_image()
	print("TEX2: img=", img != null, " size=", img.get_size())
	if img != null:
		print("TEX2: center px=", img.get_pixel(50, 64), " corner px=", img.get_pixel(5, 5), " format=", img.get_format())
	quit(0)
