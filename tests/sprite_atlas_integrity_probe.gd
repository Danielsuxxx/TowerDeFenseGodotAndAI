extends SceneTree

const UnitSpriteLibrary = preload("res://scripts/ui/unit_sprite_library.gd")

const SHEETS := [
	"res://assets/generated/runtime/units/sailor_battlefield_sheet.png",
	"res://assets/generated/runtime/units/spectator_battlefield_sheet.png",
	"res://assets/generated/runtime/units/hunter_battlefield_sheet.png",
	"res://assets/generated/runtime/units/arbiter_battlefield_sheet.png",
	"res://assets/generated/runtime/units/seer_battlefield_sheet.png",
	"res://assets/generated/runtime/enemies/fog_zombie_sheet.png",
	"res://assets/generated/runtime/enemies/mirror_wraith_sheet.png",
	"res://assets/generated/runtime/enemies/iron_abomination_sheet.png",
	"res://assets/generated/runtime/enemies/corruption_preacher_sheet.png",
	"res://assets/generated/runtime/enemies/ritual_berserker_sheet.png",
	"res://assets/generated/runtime/enemies/madness_unit_sheet.png"
]

func _fail(message: String) -> void:
	push_error(message)
	print(message)
	quit(1)

func _init() -> void:
	for path: String in SHEETS:
		var texture := load(path) as Texture2D
		if texture == null:
			_fail("SPRITE_ATLAS_INTEGRITY_FAIL: cannot load %s." % path)
			return
		var image := texture.get_image()
		if image == null or image.get_size() != Vector2i(768, 384):
			_fail("SPRITE_ATLAS_INTEGRITY_FAIL: %s is not 768x384." % path)
			return
		for row in range(UnitSpriteLibrary.ROWS):
			for column in range(UnitSpriteLibrary.COLUMNS):
				if not _frame_is_valid(image, row, column):
					_fail("SPRITE_ATLAS_INTEGRITY_FAIL: broken or edge-clipped frame %s r%d c%d." % [path, row, column])
					return
	print("SPRITE_ATLAS_INTEGRITY_PASS: all eleven 8x4 sheets have populated frames and transparent cell margins.")
	quit(0)

func _frame_is_valid(image: Image, row: int, column: int) -> bool:
	var origin := Vector2i(column * 96, row * 96)
	var opaque_pixels := 0
	for y in range(96):
		for x in range(96):
			var alpha := image.get_pixel(origin.x + x, origin.y + y).a
			if alpha > 0.05:
				opaque_pixels += 1
				if x < 2 or x >= 94 or y < 2 or y >= 94:
					return false
	return opaque_pixels >= 100
