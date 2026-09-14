extends SceneTree

const CombatFxLayerScript = preload("res://scripts/ui/combat_fx_layer.gd")

const PATHWAYS := ["tyrant", "visionary", "red_priest", "justiciar", "fool"]

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var fx: CombatFxLayer = CombatFxLayerScript.new()
	get_root().add_child(fx)
	await process_frame
	if fx.pathway_atlas == null:
		_fail("COMBAT_FX_VISUAL_FAIL: pathway atlas did not load.")
		return
	if fx.pathway_atlas.get_width() != 1024 or fx.pathway_atlas.get_height() != 1280:
		_fail("COMBAT_FX_VISUAL_FAIL: pathway atlas must be a 4x5 grid of 256px cells.")
		return

	for i in range(PATHWAYS.size()):
		fx.spawn_pathway_attack(PATHWAYS[i], Vector2(80, 100 + i * 50), Vector2(220, 100 + i * 50), Color.WHITE)
	if fx.atlas_bursts.size() != PATHWAYS.size():
		_fail("COMBAT_FX_VISUAL_FAIL: each pathway must enqueue one atlas burst.")
		return
	var seen_rows := {}
	for burst in fx.atlas_bursts:
		seen_rows[int(burst["row"])] = true
	if seen_rows.size() != PATHWAYS.size():
		_fail("COMBAT_FX_VISUAL_FAIL: pathways are not mapped to five distinct visual rows.")
		return
	if not fx.bolts.is_empty() or not fx.beams.is_empty() or not fx.rings.is_empty() or not fx.sparks.is_empty():
		_fail("COMBAT_FX_VISUAL_FAIL: legacy code-drawn effects were stacked over the authored atlas.")
		return

	fx.pathway_atlas = null
	fx.spawn_pathway_attack("justiciar", Vector2(80, 100), Vector2(220, 100), Color.WHITE)
	if fx.beams.is_empty() or fx.rings.is_empty():
		_fail("COMBAT_FX_VISUAL_FAIL: missing atlas did not activate the legacy pathway fallback.")
		return

	fx.queue_free()
	await process_frame
	print("COMBAT_FX_VISUAL_PASS: authored pathway bursts are single-source and legacy effects remain fallback-only.")
	quit(0)
