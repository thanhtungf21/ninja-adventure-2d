extends RefCounted
## Cloth cap texture and head attachment for each painted pose.

const Atlas := preload("res://art/ninja_atlas.gd")
const CAP_RECT := Rect2(146, 166, 92, 52)
const CROWN := Vector2(190, 194)
const FIT := {
	&"idle": [Vector2.ZERO, 0.0],
	&"run": [Vector2(348, 17), 0.10],
	&"slash": [Vector2(288, 403), 0.09],
	&"jump": [Vector2(626, -35), 0.02],
	&"crouch": [Vector2(925, 59), 0.17],
	&"wind": [Vector2(0, 384), 0.02],
	&"guard": [Vector2(615, 384), 0.05],
	&"dash": [Vector2(975, 403), 0.14],
}
const INK := {
	"0": Color("#252632"),
	"1": Color("#343343"),
	"2": Color("#404357"),
	"3": Color("#4d536b"),
	"4": Color("#606983"),
	"5": Color("#727d91"),
	"g": Color("#806653"),
	"h": Color("#9c8064"),
}
const PIXELS := [
	".......................",
	".........000000........",
	".......0054453300......",
	".....00454443433200....",
	"....0554443334433220...",
	"...04443332233433220...",
	"...033322223444322210..",
	"..03312223344331122210.",
	"..03222334432211222110.",
	"..02233g432211234443210",
	"...023hg21122221111100.",
	"....0000000000000000...",
	".......................",
]
static var cap_texture: ImageTexture


static func draw_fabric(canvas: CanvasItem) -> void:
	canvas.draw_texture_rect(_texture(), CAP_RECT, false)


static func head_transform(pose: StringName) -> Transform2D:
	var fit: Array = FIT[pose]
	var shift: Vector2 = fit[0]
	var pivot: Vector2 = Atlas.FRAMES[pose][1]
	var cap_angle: float = fit[1]
	return Transform2D(cap_angle, CROWN + shift - pivot - CROWN.rotated(cap_angle))


static func _texture() -> ImageTexture:
	if cap_texture == null:
		var sprite := Image.create_empty(23, PIXELS.size(), false, Image.FORMAT_RGBA8)
		for y in range(PIXELS.size()):
			var row: String = PIXELS[y]
			for x in range(row.length()):
				var pixel := row[x]
				if pixel != ".":
					sprite.set_pixel(x, y, INK[pixel])
		cap_texture = ImageTexture.create_from_image(sprite)
	return cap_texture
