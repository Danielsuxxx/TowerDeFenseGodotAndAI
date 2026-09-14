extends SceneTree

const SAMPLE_PATH := "res://assets/generated/review/units/sailor_diagonal_sample_v1.png"
const METADATA_PATH := "res://assets/generated/review/units/sailor_diagonal_sample_v1.meta.json"
const COLUMNS := 8
const ROWS := 4
const CELL_SIZE := 96


func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)


func _init() -> void:
	var texture := load(SAMPLE_PATH) as Texture2D
	if texture == null:
		_fail("SAILOR_DIAGONAL_SAMPLE_FAIL: sample texture did not import.")
		return
	var image := texture.get_image()
	if image == null or image.get_size() != Vector2i(COLUMNS * CELL_SIZE, ROWS * CELL_SIZE):
		_fail("SAILOR_DIAGONAL_SAMPLE_FAIL: sample is not a 768x384 8x4 atlas.")
		return
	for row in range(ROWS):
		for column in range(COLUMNS):
			if not _frame_is_valid(image, row, column):
				_fail("SAILOR_DIAGONAL_SAMPLE_FAIL: empty or edge-clipped frame r%d c%d." % [row, column])
				return
	var metadata_text := FileAccess.get_file_as_string(METADATA_PATH)
	var metadata = JSON.parse_string(metadata_text)
	if typeof(metadata) != TYPE_DICTIONARY:
		_fail("SAILOR_DIAGONAL_SAMPLE_FAIL: metadata is not valid JSON.")
		return
	if metadata.get("runtime_binding", true):
		_fail("SAILOR_DIAGONAL_SAMPLE_FAIL: unapproved sample is bound to runtime.")
		return
	if metadata.get("review_status", "") != "technical_pass_visual_review_required":
		_fail("SAILOR_DIAGONAL_SAMPLE_FAIL: review state is missing or inaccurate.")
		return
	print("SAILOR_DIAGONAL_SAMPLE_PASS: 32 transparent diagonal frames are technically valid and remain review-only.")
	quit(0)


func _frame_is_valid(image: Image, row: int, column: int) -> bool:
	var origin := Vector2i(column * CELL_SIZE, row * CELL_SIZE)
	var visible_pixels := 0
	for y in range(CELL_SIZE):
		for x in range(CELL_SIZE):
			var alpha := image.get_pixel(origin.x + x, origin.y + y).a
			if alpha > 0.05:
				visible_pixels += 1
				if x < 2 or x >= CELL_SIZE - 2 or y < 2 or y >= CELL_SIZE - 2:
					return false
	return visible_pixels >= 100
