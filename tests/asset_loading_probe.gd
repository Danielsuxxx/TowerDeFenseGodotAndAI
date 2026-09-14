extends SceneTree

const UnitSpriteLibrary = preload("res://scripts/ui/unit_sprite_library.gd")
const TitleLayerScript = preload("res://scripts/ui/title_layer.gd")

const CARD_IDS := [
	"CARD_SAILOR_S9",
	"CARD_MINDREADER_S9",
	"CARD_HUNTER_S9",
	"CARD_JUDGE_S9",
	"CARD_DIVINER_S9"
]

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	for card_id: String in CARD_IDS:
		var portrait := UnitSpriteLibrary.portrait_for_card(card_id)
		if portrait == null or portrait.get_width() <= 0 or portrait.get_height() <= 0:
			_fail("ASSET_LOADING_FAIL: portrait unavailable for %s." % card_id)
			return
	var title := TitleLayerScript.new()
	title.configure(ThemeDB.fallback_font)
	if title._art == null:
		_fail("ASSET_LOADING_FAIL: imported title art unavailable.")
		return
	title.free()
	UnitSpriteLibrary._portrait_cache.clear()
	print("ASSET_LOADING_PASS: title art and five portraits load through imported resources.")
	quit(0)
