extends Node2D

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const CombatStateScript = preload("res://scripts/services/combat_state.gd")
const CombatRuntimeCoordinatorScript = preload("res://scripts/services/combat_runtime_coordinator.gd")
const CombatEventResolverScript = preload("res://scripts/services/combat_event_resolver.gd")
const CombatLoopOrchestratorScript = preload("res://scripts/services/combat_loop_orchestrator.gd")
const BattlefieldSlotGeometry = preload("res://scripts/services/battlefield_slot_geometry.gd")
const RuntimeCaptureServiceScript = preload("res://scripts/services/runtime_capture_service.gd")
const MainInputRouter = preload("res://scripts/services/main_input_router.gd")
const BattlefieldRendererScript = preload("res://scripts/ui/battlefield_renderer.gd")
const FormationOverlayRendererScript = preload("res://scripts/ui/formation_overlay_renderer.gd")
const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const MainUiText = preload("res://scripts/ui/main_ui_text.gd")
const CombatFxLayer = preload("res://scripts/ui/combat_fx_layer.gd")
const FxParticleBurst = preload("res://scripts/ui/fx_particle_burst.gd")
const SaveService = preload("res://scripts/services/save_service.gd")
const HudLayout = preload("res://scripts/ui/hud_layout.gd")
const MainHudStateBuilder = preload("res://scripts/ui/main_hud_state_builder.gd")
const UNIT_SCENE = preload("res://scenes/towers/transcendent_unit.tscn")

const VIEW_SIZE := BattlefieldLayout.VIEW_SIZE
const SLOT_SIZE := BattlefieldLayout.SLOT_SIZE
const CARD_SIZE := BattlefieldLayout.CARD_SIZE
var ANCHOR_POSITION: Vector2
const CALIBRATION_GUIDE_COLOR := Color(0.95, 0.82, 0.42, 0.70)
const SPAWN_INTERVAL := BattlefieldLayout.SPAWN_INTERVAL
const WAVE_START_DELAY := BattlefieldLayout.WAVE_START_DELAY
var ENEMY_ROUTES: Array
var INGRESS_POINTS: Dictionary
var APPROACH_NODES: Dictionary
var RITUAL_NODES: Array

var session: GameSession
var combat_state
var slots: Array[Dictionary] = []
var feedback := ""
var feedback_color := Color("#9dd7d1")
var feedback_age := 0.0
var hover_slot_id := ""
var ui_font: FontFile = FontFile.new()
var map_background: Texture2D = null
var units_by_slot: Dictionary = {}
var show_calibration := false
var focused_enemy: TowerDefenseEnemy = null
var battlefield_renderer := BattlefieldRendererScript.new()
var formation_overlay_renderer := FormationOverlayRendererScript.new()
var combat_runtime := CombatRuntimeCoordinatorScript.new()
var combat_event_resolver := CombatEventResolverScript.new()
var combat_loop_orchestrator := CombatLoopOrchestratorScript.new()
var runtime_capture_service := RuntimeCaptureServiceScript.new()
var enemy_definitions: Dictionary:
	get:
		return combat_runtime.enemy_definitions
	set(value):
		combat_runtime.enemy_definitions = value

# Legacy probe compatibility fields. Tests still poke these directly.
var spawn_queue: Array[Dictionary] = []
var spawn_elapsed := 0.0
var spawn_active := false
var route_spawn_flash: Array[float] = []
var combat_popups: Array[Dictionary] = []
var anchor_pulse := 0.0
var anchor_danger_flash := 0.0
var madness_alert_age := 0.0
var madness_event_count := 0
var combat_intro_age := 0.0
var wave_total_enemies := 0
var wave_spawned_enemies := 0
var wave_killed_enemies := 0
var wave_leaked_enemies := 0
var wave_suppressed_enemies := 0
var wave_spirit_gained := 0
var last_wave_summary := ""

var brass_dark := Color("#71562d")
var brass := Color("#c59a51")
var spirit := Color("#69d9dc")
var parchment := Color("#26343b")
var warning := Color("#d45b66")
var route_entry := Color(0.49, 0.26, 0.46, 0.26)

func _ready() -> void:
	ANCHOR_POSITION = BattlefieldLayout.ANCHOR_POSITION
	ENEMY_ROUTES = BattlefieldLayout.ENEMY_ROUTES
	INGRESS_POINTS = BattlefieldLayout.INGRESS_POINTS
	APPROACH_NODES = BattlefieldLayout.APPROACH_NODES
	RITUAL_NODES = BattlefieldLayout.RITUAL_NODES
	var font_error := ui_font.load_dynamic_font("res://assets/ui/fonts/NotoSansSC-wght.ttf")
	assert(font_error == OK)
	session = GameSessionScript.new()
	combat_state = CombatStateScript.new()
	combat_state.reset_all(ENEMY_ROUTES.size())
	combat_runtime.configure_runtime(ENEMY_ROUTES, $World/RuntimeEnemies, _on_enemy_damaged, _on_enemy_defeated, _on_enemy_reached_anchor)
	_sync_legacy_refs_from_combat_state()
	session.changed.connect(_on_session_changed)
	_create_slots()
	$World/BattlefieldRenderer.host_main = self
	$HUD/HudRenderer.main_ref = self
	$MapSelect/MapSelectRenderer.configure(ui_font)
	$MapSelect/MapSelectRenderer.map_chosen.connect(_on_map_chosen)
	$Guide/GuideRenderer.configure(session, ui_font, slots)
	$Guide/GuideRenderer.guide_finished.connect(_on_guide_finished)
	$Title/TitleRenderer.configure(ui_font)
	$Title/TitleRenderer.title_dismissed.connect(_on_title_dismissed)
	queue_redraw()
	_apply_demo_board_if_requested()
	_boot_flow()
	runtime_capture_service.request_startup_capture(self, get_viewport())
	_auto_pick_map_if_requested()

## 测试钩子：CODEX_AUTO_PICK_MAP=inner_harbor 时启动后自动走选关路径（真实渲染环境复现用）
func _auto_pick_map_if_requested() -> void:
	var pick := OS.get_environment("CODEX_AUTO_PICK_MAP").strip_edges()
	if pick.is_empty():
		return
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return
	_on_map_chosen(pick)

static var _skip_boot_select := false

func _boot_flow() -> void:
	if OS.get_environment("CODEX_DEMO_BOARD") == "1":
		return
	if OS.get_environment("CODEX_SKIP_BOOT") == "1":
		return
	if _skip_boot_select:
		_skip_boot_select = false
		return
	$Title/TitleRenderer.open()

func _on_title_dismissed() -> void:
	if not SaveService.seen_guide():
		$Guide/GuideRenderer.begin()
	else:
		$MapSelect/MapSelectRenderer.open()

func _on_guide_finished() -> void:
	$MapSelect/MapSelectRenderer.open()

func _on_map_chosen(map_id: String) -> void:
	# 输入事件里直接 reload 有重入风险（旧场景节点还在输入回调栈上），统一延迟到帧末
	_deferred_map_switch.call_deferred(map_id)

func _deferred_map_switch(map_id: String) -> void:
	_skip_boot_select = true
	if map_id != BattlefieldLayout.active_map_id():
		BattlefieldLayout.set_active_map(map_id)
	get_tree().reload_current_scene()

func _victory_stars() -> int:
	if session.anchor_integrity >= 10:
		return 3
	if session.anchor_integrity >= 6:
		return 2
	return 1

func _apply_demo_board_if_requested() -> void:
	if OS.get_environment("CODEX_DEMO_BOARD") != "1":
		return
	var demo_deployments := [
		["CARD_SAILOR_S9", "SLOT-02"],
		["CARD_HUNTER_S9", "SLOT-06"],
		["CARD_MINDREADER_S9", "SLOT-15"],
		["CARD_JUDGE_S9", "SLOT-17"],
		["CARD_DIVINER_S9", "SLOT-10"]
	]
	session.current_spirit = 999
	for deployment: Array in demo_deployments:
		session.select_card(String(deployment[0]))
		var result: Dictionary = session.try_deploy(String(deployment[1]))
		if bool(result.get("success", false)):
			_spawn_unit(String(deployment[1]), result["unit"])
	_start_wave()
	_demo_delayed_capture()

func _demo_delayed_capture() -> void:
	await get_tree().create_timer(9.0).timeout
	var capture_path := ProjectSettings.globalize_path("res://work/runtime-captures/latest.png")
	await runtime_capture_service.capture_to_path(self, get_viewport(), capture_path, 1)

var _prev_phase := ""

func _on_phase_transition(new_phase: String) -> void:
	if new_phase != GameSession.COMBAT:
		_settle_units_to_idle()
	if new_phase == GameSession.VICTORY:
		SaveService.record_map_clear(BattlefieldLayout.active_map_id(), _victory_stars())
		_play_sound("victory")
	elif new_phase == GameSession.DEFEAT:
		_play_sound("defeat")

func _settle_units_to_idle() -> void:
	for unit_variant in units_by_slot.values():
		if is_instance_valid(unit_variant):
			var runtime_unit: TranscendentUnit = unit_variant
			runtime_unit.settle_to_idle()

func capture_runtime_snapshot_to(absolute_path: String, delay_frames: int = 1) -> String:
	return await runtime_capture_service.capture_to_path(self, get_viewport(), absolute_path, delay_frames)

func _create_slots() -> void:
	slots = BattlefieldLayout.build_slots()

func _process(delta: float) -> void:
	_sync_combat_state_from_legacy_fields()
	if feedback_age > 0.0:
		feedback_age -= delta
		queue_redraw()
	if combat_state.tick_visuals(delta):
		queue_redraw()
	if focused_enemy != null and not is_instance_valid(focused_enemy):
		focused_enemy = null
		queue_redraw()
	if session.phase == GameSession.COMBAT:
		_process_combat(delta)
	if session.phase != _prev_phase:
		_on_phase_transition(session.phase)
		_prev_phase = session.phase
	_apply_screen_shake()
	_sync_legacy_refs_from_combat_state()

func _apply_screen_shake() -> void:
	var fx_node := get_node_or_null("World/RuntimeProjectiles")
	if fx_node == null or not ("shake_strength" in fx_node):
		return
	var strength: float = fx_node.shake_strength
	if strength > 0.05:
		$World.position = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
	elif $World.position != Vector2.ZERO:
		$World.position = Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		hover_slot_id = MainInputRouter.slot_at(event.position, slots, SLOT_SIZE)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if session.phase == GameSession.VICTORY or session.phase == GameSession.DEFEAT:
			if HudLayout.result_button_rect("retry").has_point(event.position):
				_skip_boot_select = true
				get_tree().reload_current_scene()
				return
			if HudLayout.result_button_rect("select").has_point(event.position):
				$MapSelect/MapSelectRenderer.open()
				return
			return
		var action_id := MainInputRouter.action_at(event.position)
		if not action_id.is_empty():
			_activate_action(action_id)
			return
		if session.phase == GameSession.COMBAT:
			var enemy := combat_runtime.pick_enemy_at(event.position, $World/RuntimeEnemies)
			if enemy != null:
				focused_enemy = enemy
				_play_sound("ui_click", -5.0)
				_set_feedback(MainUiText.focus_feedback(enemy.enemy_id), spirit)
				return
		var card_index := MainInputRouter.card_at(event.position, session.hand.size())
		if card_index >= 0:
			var selected_card: Dictionary = session.hand[card_index]
			session.select_card(String(selected_card["id"]))
			_play_sound("ui_click", -5.0)
			_set_feedback(MainUiText.card_selected_feedback(String(selected_card["name"])), spirit)
			return
		var slot_id := MainInputRouter.slot_at(event.position, slots, SLOT_SIZE)
		if not slot_id.is_empty():
			if session.slot_occupants.has(slot_id) and session.selected_card_id.is_empty():
				session.select_unit(slot_id)
				_play_sound("ui_click", -5.0)
				_set_feedback(session.event_log[0], spirit)
				return
			var result := session.try_deploy(slot_id)
			if bool(result["success"]):
				_spawn_unit(slot_id, result["unit"])
				_play_sound("deploy")
			_set_feedback(String(result["reason"]), spirit if bool(result["success"]) else warning)
			return
	if event is InputEventKey and event.pressed and not event.echo:
		var command := MainInputRouter.key_command(event.keycode, not session.selected_slot_id.is_empty())
		if String(command.get("type", "")) == "action":
			_activate_action(String(command["id"]))
		elif String(command.get("type", "")) == "toggle_calibration":
			show_calibration = not show_calibration
			_set_feedback("Calibration %s" % ("ON" if show_calibration else "OFF"), spirit)

func _on_session_changed() -> void:
	queue_redraw()

func _set_feedback(text: String, color: Color) -> void:
	feedback = text
	feedback_color = color
	feedback_age = 3.0
	queue_redraw()

func _add_combat_popup(world_position: Vector2, text: String, color: Color, lifetime: float = 0.95) -> void:
	combat_state.add_popup(world_position, text, color, lifetime)
	_sync_legacy_refs_from_combat_state()
	queue_redraw()

func _play_sound(sound_id: String, volume_db: float = 0.0) -> void:
	if has_node("AudioDirector"):
		$AudioDirector.play_sfx(sound_id, volume_db)

func _activate_action(action_id: String, promote_roll: float = -1.0) -> void:
	_play_sound("ui_click", -5.0)
	match action_id:
		"primary":
			if session.phase == GameSession.WAVE_CLEAR:
				var advanced := session.acknowledge_wave_clear()
				_set_feedback(String(advanced["reason"]), spirit if bool(advanced["success"]) else warning)
			elif session.phase == GameSession.PREPARE:
				_start_wave()
			elif session.phase == GameSession.VICTORY or session.phase == GameSession.DEFEAT:
				_restart_session()
		"promote":
			if session.selected_slot_id.is_empty():
				_set_feedback(MainUiText.feedback_need_unit_for_promote(), warning)
				return
			var slot_id := session.selected_slot_id
			var slot_pos := BattlefieldSlotGeometry.slot_center(slots, slot_id)
			var before_unit: Dictionary = session.slot_occupants.get(slot_id, {}).duplicate(true)
			var promotion := session.try_promote(slot_id, promote_roll)
			if bool(promotion["success"]) and bool(promotion["madness"]):
				_play_sound("madness")
				_remove_unit(slot_id)
				_spawn_madness_enemy(slot_id, promotion["unit"])
				FxParticleBurst.madness($World/RuntimeProjectiles, slot_pos)
				_add_combat_popup(slot_pos + Vector2(0, -36), MainUiText.promotion_popup(String(promotion["unit"]["name"])), warning, 1.1)
				_set_feedback(MainUiText.madness_promotion_feedback(String(before_unit.get("name", "Unknown")), String(promotion["unit"].get("name", "Unknown")), int(round(float(promotion.get("rate", 0.0)) * 100.0))), warning)
			elif bool(promotion["success"]):
				_play_sound("promote")
				_refresh_unit_visual(slot_id)
				FxParticleBurst.promote($World/RuntimeProjectiles, slot_pos, Color(promotion["unit"].get("color", "#e8d39b")))
				var fx := CombatFxLayer.instance_for(self)
				if fx != null:
					fx.spawn_death_dissolve(slot_pos, Color("#e8d39b"))
				_add_combat_popup(slot_pos + Vector2(0, -36), MainUiText.promotion_popup(String(promotion["unit"]["name"])), Color("#d7e8a2"), 1.1)
				_set_feedback(MainUiText.promotion_feedback(String(before_unit.get("name", "Unknown")), String(promotion["unit"].get("name", "Unknown")), int(round(float(promotion.get("rate", 0.0)) * 100.0))), spirit)
			elif not bool(promotion["success"]):
				_set_feedback(String(promotion["reason"]), warning)
		"sell":
			if session.selected_slot_id.is_empty():
				_set_feedback(MainUiText.feedback_need_unit_for_sell(), warning)
				return
			var sell_slot_id := session.selected_slot_id
			var sell_pos := BattlefieldSlotGeometry.slot_center(slots, sell_slot_id)
			var sold := session.try_sell(sell_slot_id)
			if bool(sold["success"]):
				_remove_unit(sell_slot_id)
				FxParticleBurst.sell($World/RuntimeProjectiles, sell_pos)
				_add_combat_popup(sell_pos + Vector2(0, -30), "回收 +%d 灵性" % int(sold.get("refund", 0)), spirit, 0.95)
			_set_feedback(String(sold["reason"]), spirit if bool(sold["success"]) else warning)
		"suppress":
			if not _can_suppress_focused_madness():
				_set_feedback(MainUiText.feedback_cannot_suppress(), warning)
				return
			var suppress_result := session.try_suppress_madness(focused_enemy.enemy_id)
			if not bool(suppress_result["success"]):
				_set_feedback(String(suppress_result["reason"]), warning)
				return
			combat_state.mark_enemy_suppressed()
			_add_combat_popup(focused_enemy.position + Vector2(0, -36), MainUiText.suppress_popup(), Color("#8fe2dc"), 0.95)
			var suppressed_enemy := focused_enemy
			focused_enemy = null
			if is_instance_valid(suppressed_enemy):
				suppressed_enemy.queue_free()
			_play_sound("suppress")
			_set_feedback(String(suppress_result["reason"]), spirit)
			_sync_legacy_refs_from_combat_state()
		"restart":
			_restart_session()

func _spawn_unit(slot_id: String, unit_data: Dictionary) -> void:
	var instance: TranscendentUnit = UNIT_SCENE.instantiate()
	instance.position = BattlefieldSlotGeometry.slot_center(slots, slot_id)
	instance.configure(unit_data, slot_id)
	$World/RuntimeUnits.add_child(instance)
	units_by_slot[slot_id] = instance

func _refresh_unit_visual(slot_id: String) -> void:
	if units_by_slot.has(slot_id) and session.slot_occupants.has(slot_id):
		var instance: TranscendentUnit = units_by_slot[slot_id]
		instance.configure(session.slot_occupants[slot_id], slot_id)

func _remove_unit(slot_id: String) -> void:
	if units_by_slot.has(slot_id):
		units_by_slot[slot_id].queue_free()
		units_by_slot.erase(slot_id)

func _restart_session() -> void:
	for child in $World/RuntimeUnits.get_children():
		child.queue_free()
	for child in $World/RuntimeEnemies.get_children():
		child.queue_free()
	for child in $World/RuntimeProjectiles.get_children():
		child.queue_free()
	units_by_slot.clear()
	combat_state.reset_all(ENEMY_ROUTES.size())
	_sync_legacy_refs_from_combat_state()
	focused_enemy = null
	session.reset()
	_set_feedback(MainUiText.restart_feedback(), spirit)

func _start_wave() -> void:
	var started := session.start_next_wave()
	if not bool(started["success"]):
		_set_feedback(String(started["reason"]), warning)
		return
	combat_state.begin_wave(
		started["definitions"],
		ENEMY_ROUTES.size(),
		WAVE_START_DELAY,
		String(started.get("intent_id", "")),
		String(started.get("intent_title", "")),
		String(started.get("intent_hint", ""))
	)
	_sync_legacy_refs_from_combat_state()
	_play_sound("wave_start")
	_set_feedback(MainUiText.wave_start_intent_feedback(int(started["wave"]), String(started.get("intent_title", "")), String(started.get("intent_hint", ""))), warning)

func _process_combat(delta: float) -> void:
	var step := combat_loop_orchestrator.process_step(
		delta,
		combat_state,
		combat_runtime,
		units_by_slot,
		$World/RuntimeEnemies,
		focused_enemy,
		SPAWN_INTERVAL
	)
	for spawn_result_variant in step["spawn_results"]:
		var spawn_result: Dictionary = spawn_result_variant
		var entry_point: Vector2 = spawn_result["entry_point"]
		_add_combat_popup(entry_point + Vector2(0, -18), MainUiText.spawn_popup(), Color("#d7c99f"), 0.75)
	if bool(step["ready_to_resolve"]):
		var completion := combat_loop_orchestrator.resolve_wave_completion(session, combat_state, warning, spirit)
		if not completion.is_empty():
			_set_feedback(String(completion["summary"]), Color(completion["color"]))
			_sync_legacy_refs_from_combat_state()

func _spawn_enemy(request: Dictionary) -> void:
	var spawn_result := combat_runtime.spawn_enemy(request)
	combat_state.mark_enemy_spawned(int(spawn_result["route_index"]))
	var entry_point: Vector2 = spawn_result["entry_point"]
	_add_combat_popup(entry_point + Vector2(0, -18), MainUiText.spawn_popup(), Color("#d7c99f"), 0.75)

func _spawn_madness_enemy(slot_id: String, unit_data: Dictionary) -> void:
	var slot_center := BattlefieldSlotGeometry.slot_center(slots, slot_id)
	var closest_slot := BattlefieldSlotGeometry.closest_other_slot_center(slots, slot_id)
	var pathway_label: String = String(unit_data.get("pathway_label", unit_data.get("pathway", "Unknown")))
	combat_runtime.spawn_madness_enemy(
		slot_center,
		closest_slot,
		ANCHOR_POSITION,
		unit_data,
		$World/RuntimeEnemies,
		_on_enemy_damaged,
		_on_enemy_defeated,
		_on_enemy_reached_anchor
	)
	combat_state.mark_madness_spawned()
	_sync_legacy_refs_from_combat_state()
	_add_combat_popup(slot_center + Vector2(0, -54), MainUiText.madness_spawn_popup(pathway_label), Color("#ff9eb9"), 1.15)
	_set_feedback(MainUiText.madness_spawn_feedback(String(unit_data.get("name", "Unknown unit"))), warning)

func _on_enemy_damaged(enemy: TowerDefenseEnemy, amount: float) -> void:
	var popup := combat_event_resolver.resolve_damage_popup(enemy, amount)
	if popup.is_empty():
		return
	_add_combat_popup(Vector2(popup["position"]), String(popup["text"]), Color("#f2d78b"), float(popup["lifetime"]))

func _on_enemy_defeated(enemy: TowerDefenseEnemy) -> void:
	var enemy_pos := enemy.global_position
	var enemy_tint: Color = enemy.tint
	var result := combat_event_resolver.resolve_enemy_defeated(enemy, focused_enemy, combat_state, session)
	if result.is_empty():
		return
	var fx := CombatFxLayer.instance_for(self)
	if fx != null:
		fx.spawn_death_dissolve(enemy_pos + Vector2(0, -14), enemy_tint.lightened(0.35))
		FxParticleBurst.kill($World/RuntimeProjectiles, enemy_pos + Vector2(0, -14), enemy_tint.lightened(0.35))
	if bool(result["clear_focus"]):
		focused_enemy = null
	_add_combat_popup(Vector2(result["popup_position"]), MainUiText.spirit_popup(int(result["reward"])), spirit, 0.95)
	_sync_legacy_refs_from_combat_state()
	var resolved_enemy: TowerDefenseEnemy = result["queue_free_enemy"]
	if is_instance_valid(resolved_enemy):
		resolved_enemy.queue_free()

func _on_enemy_reached_anchor(enemy: TowerDefenseEnemy) -> void:
	var result := combat_event_resolver.resolve_enemy_reached_anchor(enemy, focused_enemy, combat_state, session)
	if result.is_empty():
		return
	var fx := CombatFxLayer.instance_for(self)
	if fx != null:
		fx.spawn_anchor_hit(ANCHOR_POSITION)
		FxParticleBurst.anchor_hit($World/RuntimeProjectiles, ANCHOR_POSITION)
	if bool(result["clear_focus"]):
		focused_enemy = null
	_add_combat_popup(ANCHOR_POSITION + Vector2(0, -58), MainUiText.anchor_damage_popup(), warning, 1.1)
	_set_feedback(MainUiText.anchor_hit_feedback(combat_state.current_wave_intent_title), warning)
	if String(result["summary_kind"]) == "defeat":
		combat_state.last_wave_summary = MainUiText.defeat_summary(session.wave, combat_state.wave_killed_enemies, combat_state.wave_leaked_enemies)
	_sync_legacy_refs_from_combat_state()
	var resolved_enemy: TowerDefenseEnemy = result["queue_free_enemy"]
	if is_instance_valid(resolved_enemy):
		resolved_enemy.queue_free()

func _sync_combat_state_from_legacy_fields() -> void:
	combat_state.spawn_queue = spawn_queue
	combat_state.spawn_elapsed = spawn_elapsed
	combat_state.spawn_active = spawn_active
	combat_state.route_spawn_flash = route_spawn_flash
	combat_state.combat_popups = combat_popups
	combat_state.anchor_pulse = anchor_pulse
	combat_state.anchor_danger_flash = anchor_danger_flash
	combat_state.madness_alert_age = madness_alert_age
	combat_state.madness_event_count = madness_event_count
	combat_state.combat_intro_age = combat_intro_age
	combat_state.wave_total_enemies = wave_total_enemies
	combat_state.wave_spawned_enemies = wave_spawned_enemies
	combat_state.wave_killed_enemies = wave_killed_enemies
	combat_state.wave_leaked_enemies = wave_leaked_enemies
	combat_state.wave_suppressed_enemies = wave_suppressed_enemies
	combat_state.wave_spirit_gained = wave_spirit_gained
	combat_state.last_wave_summary = last_wave_summary

func _sync_legacy_refs_from_combat_state() -> void:
	spawn_queue = combat_state.spawn_queue
	spawn_elapsed = combat_state.spawn_elapsed
	spawn_active = combat_state.spawn_active
	route_spawn_flash = combat_state.route_spawn_flash
	combat_popups = combat_state.combat_popups
	anchor_pulse = combat_state.anchor_pulse
	anchor_danger_flash = combat_state.anchor_danger_flash
	madness_alert_age = combat_state.madness_alert_age
	madness_event_count = combat_state.madness_event_count
	combat_intro_age = combat_state.combat_intro_age
	wave_total_enemies = combat_state.wave_total_enemies
	wave_spawned_enemies = combat_state.wave_spawned_enemies
	wave_killed_enemies = combat_state.wave_killed_enemies
	wave_leaked_enemies = combat_state.wave_leaked_enemies
	wave_suppressed_enemies = combat_state.wave_suppressed_enemies
	wave_spirit_gained = combat_state.wave_spirit_gained
	last_wave_summary = combat_state.last_wave_summary

func _draw() -> void:
	battlefield_renderer.draw_background(self, map_background, VIEW_SIZE, session, combat_state)
	_draw_combat_popups()
	if show_calibration:
		_draw_calibration_layer()

func _draw_board_overlay(overlay: Node2D) -> void:
	battlefield_renderer.draw_grid_board(overlay, ui_font, slots, session, hover_slot_id, brass, brass_dark, spirit, true)
	battlefield_renderer.draw_ritual_field(overlay, RITUAL_NODES, APPROACH_NODES)
	battlefield_renderer.draw_routes(overlay, INGRESS_POINTS, ENEMY_ROUTES, combat_state.route_spawn_flash, route_entry)
	battlefield_renderer.draw_anchor(overlay, ANCHOR_POSITION, brass_dark, spirit, combat_state.anchor_pulse, ui_font, MainUiText.anchor_label())
	formation_overlay_renderer.draw(overlay, slots, SLOT_SIZE, session, ui_font, brass, spirit)
	battlefield_renderer.draw_slots_and_units(overlay, slots, SLOT_SIZE, session, hover_slot_id, ui_font, brass, brass_dark, spirit)
	_draw_focus_indicator(overlay)

func _draw_focus_indicator(host: Node2D = null) -> void:
	if focused_enemy == null or not is_instance_valid(focused_enemy):
		return
	var target_host: Node2D = host if host != null else self
	var p := focused_enemy.visual_world_position()
	target_host.draw_arc(p, 23.0 * focused_enemy.danger_scale, 0.0, TAU, 32, Color("#f2d78b"), 2.0)
	target_host.draw_string(ui_font, p + Vector2(-30, -35), MainUiText.focus_marker(), HORIZONTAL_ALIGNMENT_CENTER, 60, 13, Color("#f2d78b"))

func _draw_combat_popups() -> void:
	for popup in combat_state.combat_popups:
		var age_ratio := clampf(float(popup["age"]) / float(popup["lifetime"]), 0.0, 1.0)
		var popup_color: Color = Color(popup["color"])
		popup_color.a = 0.25 + 0.75 * age_ratio
		var popup_position: Vector2 = popup["position"]
		draw_string(ui_font, popup_position, String(popup["text"]), HORIZONTAL_ALIGNMENT_CENTER, 96, 14, popup_color)

func _draw_calibration_layer() -> void:
	for route_index in range(ENEMY_ROUTES.size()):
		var route: Array = ENEMY_ROUTES[route_index]
		for point_index in range(route.size()):
			var point: Vector2 = route[point_index]
			draw_circle(point, 6.0, CALIBRATION_GUIDE_COLOR)
			draw_string(ui_font, point + Vector2(8, -8), "R%d-P%d" % [route_index + 1, point_index + 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CALIBRATION_GUIDE_COLOR)
	for slot in slots:
		var center: Vector2 = slot["center"]
		draw_line(center + Vector2(-10, 0), center + Vector2(10, 0), CALIBRATION_GUIDE_COLOR, 1.0, false)
		draw_line(center + Vector2(0, -10), center + Vector2(0, 10), CALIBRATION_GUIDE_COLOR, 1.0, false)
	for ingress_id in INGRESS_POINTS:
		var ingress_point: Vector2 = INGRESS_POINTS[ingress_id]
		draw_circle(ingress_point, 7.0, CALIBRATION_GUIDE_COLOR)
		draw_string(ui_font, ingress_point + Vector2(10, -10), String(ingress_id), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CALIBRATION_GUIDE_COLOR)
	for ritual_variant in RITUAL_NODES:
		var ritual_node: Dictionary = ritual_variant
		var ritual_position: Vector2 = ritual_node["position"]
		draw_arc(ritual_position, float(ritual_node["radius"]), 0.0, TAU, 24, CALIBRATION_GUIDE_COLOR, 1.0)
		draw_string(ui_font, ritual_position + Vector2(10, 0), String(ritual_node["id"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CALIBRATION_GUIDE_COLOR)
	draw_circle(ANCHOR_POSITION, 8.0, CALIBRATION_GUIDE_COLOR)
	draw_string(ui_font, ANCHOR_POSITION + Vector2(10, -10), "ANCHOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CALIBRATION_GUIDE_COLOR)

func build_hud_state() -> Dictionary:
	return MainHudStateBuilder.build(self)

func _selection_detail_text() -> String:
	return MainHudStateBuilder.selection_detail_text(self)

func _hud_message_payload() -> Dictionary:
	return MainHudStateBuilder.hud_message_payload(self)

func _selection_detail_is_default_prompt(selection_detail: String) -> bool:
	return MainHudStateBuilder.selection_detail_is_default_prompt(selection_detail)

func _can_suppress_focused_madness() -> bool:
	return session.phase == GameSession.COMBAT and focused_enemy != null and is_instance_valid(focused_enemy) and focused_enemy.enemy_id.begins_with("madness_") and session.current_spirit >= session.suppression_cost()

func _combat_pressure_text() -> String:
	return MainHudStateBuilder.combat_pressure_text(self)

func _combat_tactical_hint() -> String:
	return MainHudStateBuilder.combat_tactical_hint(self)
