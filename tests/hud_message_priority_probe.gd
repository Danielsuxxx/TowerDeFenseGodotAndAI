extends SceneTree

const MainScene = preload("res://scenes/main.tscn")

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame

	var default_payload: Dictionary = main._hud_message_payload()
	if String(default_payload.get("source", "")) != "prepare_advice":
		_fail("HUD_MESSAGE_FAIL: prepare state should surface lightweight formation advice before generic prompts.")
		return
	if not String(default_payload.get("text", "")).contains("Intercept") and not String(default_payload.get("text", "")).contains("line"):
		_fail("HUD_MESSAGE_FAIL: prepare advice should carry formation context.")
		return

	main._set_feedback("Temporary feedback", Color("#ffffff"))
	var feedback_payload: Dictionary = main._hud_message_payload()
	if String(feedback_payload.get("source", "")) != "feedback":
		_fail("HUD_MESSAGE_FAIL: transient feedback should override lower-priority HUD text.")
		return
	if String(feedback_payload.get("text", "")).contains(" | "):
		_fail("HUD_MESSAGE_FAIL: transient feedback should not be concatenated with other HUD text.")
		return

	main.feedback = ""
	main.feedback_age = 0.0
	main.session.select_card("CARD_SAILOR_S9")
	var card_payload: Dictionary = main._hud_message_payload()
	if String(card_payload.get("source", "")) != "selection":
		_fail("HUD_MESSAGE_FAIL: selected card should drive the HUD message.")
		return
	if not String(card_payload.get("text", "")).begins_with("Card:"):
		_fail("HUD_MESSAGE_FAIL: selected card HUD text should be brief and card-first.")
		return
	if String(card_payload.get("text", "")).contains("Selected ") and String(card_payload.get("text", "")).contains("Click"):
		_fail("HUD_MESSAGE_FAIL: selected card HUD text should be compact, not a repeated tutorial sentence.")
		return

	print("HUD_MESSAGE_PASS: HUD message priority stays single-focus and concise.")
	quit(0)
