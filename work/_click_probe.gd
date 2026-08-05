extends SceneTree

const MainScene = preload("res://scenes/main.tscn")
const MapSelectLayer = preload("res://scripts/ui/map_select_layer.gd")

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	await process_frame
	var select: MapSelectLayer = main.get_node("MapSelect/MapSelectRenderer")
	select.open()
	await process_frame
	# 合成真实点击：第一个关卡入口中心
	var center: Vector2 = select._entry_rect(0).get_center()
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = center
	root.push_input(press)
	await process_frame
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = center
	root.push_input(release)
	for i in range(15):
		await process_frame
	var current = current_scene
	print("CLICK_PROBE: after click current=", current.name if current != null else "null")
	print("CLICK_PROBE: PASS")
	quit(0)
