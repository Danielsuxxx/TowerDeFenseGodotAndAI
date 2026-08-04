extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const BattlefieldLayout = preload("res://scripts/config/battlefield_layout.gd")
const PrepareAdvisorService = preload("res://scripts/services/prepare_advisor_service.gd")

func _init() -> void:
	var session: GameSession = GameSessionScript.new()
	var slots := BattlefieldLayout.build_slots()

	var opening_advice := PrepareAdvisorService.build_advice(session, slots, session.next_wave_preview())
	assert(String(opening_advice["title"]).contains("Intercept"))
	assert(String(opening_advice["body"]).contains("intercept"))

	session.select_card("CARD_HUNTER_S9")
	var hunter := session.try_deploy("SLOT-04")
	assert(hunter.success)
	session.current_spirit = 200
	session.select_unit("SLOT-04")
	var mid_advice := PrepareAdvisorService.build_advice(session, slots, {"wave": 3, "total": 7, "headline": "Iron Abominations x2", "dominant_enemy_id": "iron_abomination", "pressure_hint": ""})
	assert(String(mid_advice["title"]).contains("Promotion window"))
	assert(String(mid_advice["body"]).contains("durable"))

	session.current_spirit = 10
	var boss_advice := PrepareAdvisorService.build_advice(session, slots, {"wave": 4, "total": 9, "headline": "Ritual Berserker x1", "dominant_enemy_id": "ritual_berserker", "pressure_hint": ""})
	assert(String(boss_advice["title"]).contains("Spirit reserve"))
	print("PREPARE_ADVICE_PASS: prepare-phase signals react to formation, promotion windows, and boss pressure.")
	quit(0)
