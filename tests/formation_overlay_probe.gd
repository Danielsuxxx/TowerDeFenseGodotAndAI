extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const FormationOverlayRenderer = preload("res://scripts/ui/formation_overlay_renderer.gd")

func _init() -> void:
	var session: GameSession = GameSessionScript.new()
	var slots := BattlefieldLayout.build_slots()

	session.select_card("CARD_SAILOR_S9")
	var first := session.try_deploy("SLOT-01")
	assert(first.success)
	session.select_card("CARD_MINDREADER_S9")
	var second := session.try_deploy("SLOT-02")
	assert(second.success)

	var renderer := FormationOverlayRenderer.new()
	assert(renderer != null)
	var links := renderer.build_links(slots, session)
	assert(links.size() >= 1)
	assert(not bool(links[0].get("active_synergy", true)))
	assert(String(slots[0]["zone"]) == "INTERCEPT")
	assert(String(slots[8]["zone"]) == "REAR")  # SLOT-10
	assert(String(slots[12]["zone"]) == "WEAVE")  # SLOT-15
	assert(String(slots[14]["zone"]) == "ANCHOR")  # SLOT-18
	print("FORMATION_OVERLAY_PASS: formation zones and adjacency links are available for prepare rendering.")
	quit(0)
