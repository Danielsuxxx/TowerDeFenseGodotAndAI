class_name CombatLoopOrchestrator
extends RefCounted

func process_step(delta: float, combat_state: CombatState, combat_runtime: CombatRuntimeCoordinator, units_by_slot: Dictionary, runtime_enemies: Node, focused_enemy: TowerDefenseEnemy, spawn_interval: float) -> Dictionary:
	if combat_state.combat_intro_age > 0.0:
		return {"ready_to_resolve": false, "spawn_results": []}
	var enemies := combat_runtime.collect_enemies(runtime_enemies)
	combat_runtime.tick_unit_attacks(delta, units_by_slot, enemies, focused_enemy)
	var spawn_results: Array[Dictionary] = []
	for request in combat_runtime.spawn_requests(combat_state, delta, spawn_interval):
		var spawn_result := combat_runtime.spawn_enemy(
			request,
			runtime_enemies
		)
		combat_state.mark_enemy_spawned(int(spawn_result["route_index"]))
		spawn_results.append(spawn_result)
	return {
		"ready_to_resolve": combat_state.is_wave_ready_to_resolve(runtime_enemies.get_child_count()),
		"spawn_results": spawn_results
	}

func resolve_wave_completion(session: GameSession, combat_state: CombatState, warning: Color, spirit: Color) -> Dictionary:
	var phase_before := session.phase
	session.complete_wave()
	if phase_before != GameSession.COMBAT or session.phase == GameSession.COMBAT:
		return {}
	var summary := MainUiText.wave_summary(
		session.wave,
		combat_state.wave_killed_enemies,
		combat_state.wave_leaked_enemies,
		combat_state.wave_suppressed_enemies,
		combat_state.wave_spirit_gained,
		GameSession.WAVE_CLEAR_REWARD
	)
	combat_state.last_wave_summary = summary
	return {
		"summary": summary,
		"color": spirit if session.phase != GameSession.DEFEAT else warning
	}
