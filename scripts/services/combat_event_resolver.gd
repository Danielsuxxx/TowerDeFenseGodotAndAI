class_name CombatEventResolver
extends RefCounted

func resolve_damage_popup(enemy: TowerDefenseEnemy, amount: float) -> Dictionary:
	if not is_instance_valid(enemy):
		return {}
	return {
		"position": enemy.position + Vector2(0, -28),
		"text": "-%d" % int(round(amount)),
		"lifetime": 0.55
	}

func resolve_enemy_defeated(enemy: TowerDefenseEnemy, focused_enemy: TowerDefenseEnemy, combat_state: CombatState, session: GameSession) -> Dictionary:
	if not is_instance_valid(enemy):
		return {}
	combat_state.mark_enemy_killed(enemy.reward)
	session.resolve_enemy_killed(enemy.reward)
	return {
		"clear_focus": enemy == focused_enemy,
		"queue_free_enemy": enemy,
		"popup_position": enemy.position + Vector2(0, -34),
		"reward": enemy.reward
	}

func resolve_enemy_reached_anchor(enemy: TowerDefenseEnemy, focused_enemy: TowerDefenseEnemy, combat_state: CombatState, session: GameSession) -> Dictionary:
	if not is_instance_valid(enemy):
		return {}
	combat_state.mark_enemy_leaked()
	session.resolve_enemy_reached_anchor()
	var summary := ""
	if session.phase == GameSession.DEFEAT:
		summary = "defeat"
	return {
		"clear_focus": enemy == focused_enemy,
		"queue_free_enemy": enemy,
		"summary_kind": summary
	}
