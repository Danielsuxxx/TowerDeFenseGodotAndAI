extends SceneTree

const UnitSpriteLibrary = preload("res://scripts/ui/unit_sprite_library.gd")

const CARD_IDS := [
	"CARD_SAILOR_S9",
	"CARD_MINDREADER_S9",
	"CARD_HUNTER_S9",
	"CARD_JUDGE_S9",
	"CARD_DIVINER_S9"
]
const HEADINGS := [
	Vector2.RIGHT,
	Vector2(1, 1),
	Vector2.DOWN,
	Vector2(-1, 1),
	Vector2.LEFT,
	Vector2(-1, -1),
	Vector2.UP,
	Vector2(1, -1)
]
const CELL := 96


func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)


func _init() -> void:
	for sector in range(HEADINGS.size()):
		if UnitSpriteLibrary.row_for_heading(HEADINGS[sector], true) != sector:
			_fail("UNIT_8DIR_ATLAS_FAIL: authored heading did not select exact sector row %d." % sector)
			return
	for card_id: String in CARD_IDS:
		var texture := UnitSpriteLibrary.sheet_for_card(card_id)
		if texture == null or not UnitSpriteLibrary.sheet_uses_authored_directions(texture):
			_fail("UNIT_8DIR_ATLAS_FAIL: authored atlas unavailable for %s." % card_id)
			return
		var image := texture.get_image()
		if image == null or image.get_size() != Vector2i(768, 768):
			_fail("UNIT_8DIR_ATLAS_FAIL: %s is not 768x768." % card_id)
			return
		for row in range(UnitSpriteLibrary.EIGHT_DIRECTION_ROWS):
			for column in range(UnitSpriteLibrary.COLUMNS):
				if not _frame_is_valid(image, row, column):
					_fail("UNIT_8DIR_ATLAS_FAIL: empty or edge-clipped frame %s r%d c%d." % [card_id, row, column])
					return
			if _frame_difference(image, row, 2, 4) < 180:
				_fail("UNIT_8DIR_ATLAS_FAIL: anticipation and release silhouettes are too similar for %s row %d." % [card_id, row])
				return
	var metadata_text := FileAccess.get_file_as_string("res://assets/generated/runtime/units_8dir/unit_8dir_atlases.meta.json")
	var metadata = JSON.parse_string(metadata_text)
	if typeof(metadata) != TYPE_DICTIONARY or metadata.get("status", "") != "integrated_needs_release_review":
		_fail("UNIT_8DIR_ATLAS_FAIL: catalog metadata or release-review state is invalid.")
		return
	if not metadata.has("assets") or metadata["assets"].size() != CARD_IDS.size():
		_fail("UNIT_8DIR_ATLAS_FAIL: catalog does not cover all five cards.")
		return
	print("UNIT_8DIR_ATLAS_PASS: five 8x8 atlases have exact sector rows, readable action stages, transparent margins, metadata, and runtime binding.")
	quit(0)


func _frame_is_valid(image: Image, row: int, column: int) -> bool:
	var origin := Vector2i(column * CELL, row * CELL)
	var visible_pixels := 0
	for y in range(CELL):
		for x in range(CELL):
			var alpha := image.get_pixel(origin.x + x, origin.y + y).a
			if alpha > 0.05:
				visible_pixels += 1
				if x < 1 or x >= CELL - 1 or y < 1 or y >= CELL - 1:
					return false
	return visible_pixels >= 100


func _frame_difference(image: Image, row: int, first_column: int, second_column: int) -> int:
	var first_origin := Vector2i(first_column * CELL, row * CELL)
	var second_origin := Vector2i(second_column * CELL, row * CELL)
	var different_pixels := 0
	for y in range(CELL):
		for x in range(CELL):
			var first := image.get_pixel(first_origin.x + x, first_origin.y + y)
			var second := image.get_pixel(second_origin.x + x, second_origin.y + y)
			var color_delta := absf(first.r - second.r) + absf(first.g - second.g) + absf(first.b - second.b) + absf(first.a - second.a)
			if color_delta > 0.22:
				different_pixels += 1
	return different_pixels
