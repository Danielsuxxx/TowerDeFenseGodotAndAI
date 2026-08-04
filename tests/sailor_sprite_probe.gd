extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	main.session.select_card("CARD_SAILOR_S9")
	var result: Dictionary = main.session.try_deploy("SLOT-04")
	if not bool(result.get("success", false)):
		_fail("SAILOR_SPRITE_FAIL: deploy failed.")
		return
	main._spawn_unit("SLOT-04", result["unit"])

	var unit: TranscendentUnit = main.units_by_slot.get("SLOT-04")
	if unit == null:
		_fail("SAILOR_SPRITE_FAIL: unit node missing after spawn.")
		return
	if unit.sprite_sheet == null:
		_fail("SAILOR_SPRITE_FAIL: sprite sheet was not bound to the sailor unit.")
		return
	if unit.sprite_sheet.get_size() != Vector2(768, 384):
		_fail("SAILOR_SPRITE_FAIL: sheet size is %s, expected (768, 384)." % unit.sprite_sheet.get_size())
		return

	print("SAILOR_SPRITE_PASS: sailor battlefield sheet bound to runtime unit (768x384, 8x4 cells).")
	quit(0)
