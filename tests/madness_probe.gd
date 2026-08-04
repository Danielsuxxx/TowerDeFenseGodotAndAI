extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	main.session.select_card("CARD_HUNTER_S9")
	var first_unit: Dictionary = main.session.try_deploy("SLOT-04")
	assert(first_unit.success)
	main._spawn_unit("SLOT-04", first_unit.unit)

	main.session.current_spirit = 999
	main.session.select_unit("SLOT-04")
	var promotion: Dictionary = main.session.try_promote("SLOT-04", 0.0)
	assert(promotion.success)
	assert(promotion.madness)

	main._remove_unit("SLOT-04")
	main._spawn_madness_enemy("SLOT-04", promotion.unit)

	assert(main.get_node("World/RuntimeEnemies").get_child_count() == 1)
	assert(main.madness_event_count == 1)
	assert(main.madness_alert_age > 0.0)

	var enemy := main.get_node("World/RuntimeEnemies").get_child(0)
	assert(enemy is TowerDefenseEnemy)
	var steps := 0
	while steps < 600:
		enemy._process(0.25)
		if enemy.settled:
			break
		await process_frame
		steps += 1
	assert(enemy.settled)
	assert(enemy.position.distance_to(main.ANCHOR_POSITION) < 0.5)
	print("MADNESS_PROBE_PASS: madness event spawned and walked its full route to the anchor.")
	quit(0)
