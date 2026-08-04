extends SceneTree

const GameSessionScript = preload("res://scripts/services/game_session.gd")
const MainUiText = preload("res://scripts/ui/main_ui_text.gd")

func _init() -> void:
	var session: GameSession = GameSessionScript.new()
	var preview := session.next_wave_preview()
	assert(int(preview["wave"]) == 1)
	assert(int(preview["total"]) == 10)
	assert(String(preview["headline"]) == "雾行尸 x7, 镜魅 x3")
	assert(String(preview["route_label"]).length() > 0)
	assert(String(preview["pressure_hint"]).contains("铺开"))

	var started := session.start_next_wave()
	assert(started["success"])
	session.complete_wave()
	var second_preview := session.next_wave_preview()
	assert(int(second_preview["wave"]) == 2)
	assert(int(second_preview["total"]) == 10)
	assert(String(second_preview["headline"]).contains("镜魅"))
	assert(MainUiText.wave_preview_title(second_preview).contains("下一波 2"))
	assert(MainUiText.wave_preview_title(second_preview).contains(String(second_preview["route_label"])))
	print("WAVE_PREVIEW_PASS: next-wave composition and pressure hints are exposed for prepare flow.")
	quit(0)
