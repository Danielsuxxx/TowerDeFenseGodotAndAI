extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const MainScene = preload("res://scenes/main.tscn")
const UnitScript = preload("res://scripts/entities/transcendent_unit.gd")
const UnitSpriteLibrary = preload("res://scripts/ui/unit_sprite_library.gd")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	var unit: TranscendentUnit = UnitScript.new()
	unit.configure(GameSessionScript.CARD_DEFINITIONS[0], "SLOT-01")
	main.get_node("World/RuntimeUnits").add_child(unit)
	main.units_by_slot["SLOT-01"] = unit
	unit.visual_heading = Vector2(-1.0, 0.35).normalized()
	var combat_heading := unit.visual_heading
	unit.attack_flash = 0.64
	unit.attack_windup = 0.72
	unit.visual_time = 3.4

	main._on_phase_transition(GameSessionScript.WAVE_CLEAR)
	if unit.attack_flash != 0.0 or unit.attack_windup != 0.0 or unit.visual_time != 0.0:
		_fail("UNIT_IDLE_RECOVERY_FAIL: wave settlement retained action-state timers.")
		return
	if unit.visual_heading != combat_heading:
		_fail("UNIT_IDLE_RECOVERY_FAIL: idle recovery discarded the last meaningful facing direction.")
		return
	var column := UnitSpriteLibrary.animation_column(unit.attack_flash, unit.visual_time, unit.attack_windup)
	if column != UnitSpriteLibrary.idle_column():
		_fail("UNIT_IDLE_RECOVERY_FAIL: settled unit did not resolve to the authored idle column.")
		return

	unit.attack_flash = 1.0
	unit.attack_windup = 0.0
	main._on_phase_transition(GameSessionScript.COMBAT)
	if unit.attack_flash != 1.0:
		_fail("UNIT_IDLE_RECOVERY_FAIL: entering combat incorrectly erased an active release pose.")
		return

	unit.queue_free()
	main.queue_free()
	await process_frame
	print("UNIT_IDLE_RECOVERY_PASS: combat exit returns units to idle while retaining facing.")
	quit(0)
