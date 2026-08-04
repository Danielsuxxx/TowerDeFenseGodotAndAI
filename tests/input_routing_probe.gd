extends SceneTree

const MainScene = preload("res://scenes/main.tscn")
const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")

func _init() -> void:
	seed(20260802)
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	var first_card: Dictionary = main.session.hand[0]
	_click(main, BattlefieldLayout.CARD_SIZE, Vector2(34, 602))
	assert(main.session.selected_card_id == String(first_card["id"]))

	var slot_center := _slot_center(main.slots, "SLOT-01")
	_click(main, Vector2(1, 1), slot_center)
	assert(main.session.slot_occupants.has("SLOT-01"))
	assert(main.units_by_slot.has("SLOT-01"))

	var primary_rect := BattlefieldLayout.action_rect("primary")
	_click(main, Vector2.ONE, primary_rect.get_center())
	assert(main.session.phase == GameSession.COMBAT)
	assert(main.spawn_active)
	assert(main.wave_total_enemies > 0)

	print("INPUT_ROUTING_PASS: card select, slot deploy, and start-wave clicks resolved through main scene input.")
	quit(0)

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
