extends SceneTree

const MainScene = preload("res://scenes/main.tscn")
const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const HudLayout = preload("res://scripts/ui/hud_layout.gd")

func _init() -> void:
	seed(20260802)
	OS.set_environment("CODEX_SKIP_BOOT", "1")
	OS.set_environment("CODEX_AUTO_CAPTURE", "0")
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	var first_card: Dictionary = main.session.hand[0]
	_click(main, HudLayout.card_rect(0).size, HudLayout.card_rect(0).get_center())
	if main.session.selected_card_id != String(first_card["id"]):
		_fail("INPUT_ROUTING_FAIL: first card click did not select the visible card.")
		return

	var slot_center := _slot_center(main.slots, "SLOT-01")
	_click(main, Vector2(1, 1), slot_center)
	if not main.session.slot_occupants.has("SLOT-01") or not main.units_by_slot.has("SLOT-01"):
		_fail("INPUT_ROUTING_FAIL: slot click did not deploy the selected card.")
		return

	var primary_rect := HudLayout.action_rect("primary")
	_click(main, Vector2.ONE, primary_rect.get_center())
	if main.session.phase != GameSession.COMBAT or not main.spawn_active or main.wave_total_enemies <= 0:
		_fail("INPUT_ROUTING_FAIL: primary action did not start a populated wave.")
		return

	print("INPUT_ROUTING_PASS: card select, slot deploy, and start-wave clicks resolved through main scene input.")
	quit(0)

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _click(main: Node, size: Vector2, center: Vector2) -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = center
	main._unhandled_input(press)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = center
	main._unhandled_input(release)
	await process_frame

func _slot_center(slots: Array[Dictionary], slot_id: String) -> Vector2:
	for slot in slots:
		if String(slot["id"]) == slot_id:
			return Vector2(slot["center"])
	return Vector2.ZERO
