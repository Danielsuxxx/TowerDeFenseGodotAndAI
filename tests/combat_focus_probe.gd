extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	main.session.select_card("CARD_HUNTER_S9")
	var deployed: Dictionary = main.session.try_deploy("SLOT-04")
	assert(deployed.success)
	main._spawn_unit("SLOT-04", deployed.unit)

	var nearest_request := {"id":"fog_zombie", "route":0}
	var focus_request := {"id":"fog_zombie", "route":1}
	main.enemy_definitions["fog_zombie"] = {
		"id": "fog_zombie",
		"max_health": 120.0,
		"move_speed": 0.0,
		"reward": 5,
		"color": Color("#9baeb2")
	}
	main._spawn_enemy(nearest_request)
	main._spawn_enemy(focus_request)
	await process_frame

	var enemies: Array[Node] = main.get_node("World/RuntimeEnemies").get_children()
	assert(enemies.size() == 2)
	var nearest: TowerDefenseEnemy = enemies[0]
	var focused: TowerDefenseEnemy = enemies[1]
	nearest.position = Vector2(540, 276)
	focused.position = Vector2(620, 276)
	var nearest_health := nearest.health
	var focused_health := focused.health
	main.focused_enemy = focused
	main.units_by_slot["SLOT-04"].tick_attack(2.0, enemies, main.focused_enemy)
	assert(focused.health < focused_health)
	assert(nearest.health == nearest_health)

	main.focused_enemy = null
	main.units_by_slot["SLOT-04"].attack_cooldown = 0.0
	main.units_by_slot["SLOT-04"].tick_attack(2.0, enemies, main.focused_enemy)
	assert(nearest.health < nearest_health)
	print("COMBAT_FOCUS_PASS: selected target is prioritized and fallback remains nearest enemy.")
	quit(0)
