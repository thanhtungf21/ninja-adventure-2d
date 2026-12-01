extends RefCounted
## Cloth cap study against the original Forest character atlas.

const ACTOR := preload("res://art/actor_art.gd")
const EARLIER_CAP := preload("res://art/concepts/layered-ninja/cloth_hat.gd")
const CAP_RECT := Rect2(146, 166, 92, 52)
const CROWN := Vector2(190, 194)
const FIT := {
	&"idle": [Vector2.ZERO, 0.0],
	&"run": [Vector2(348, 17), 0.10],
	&"slash": [Vector2(288, 403), 0.09],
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


static func draw(canvas: CanvasItem, pose: StringName, face: float, stride: float, previous: bool) -> void:
	canvas.draw_set_transform_matrix(body_transform(pose, face, stride) * head_transform(pose))
	if previous:
		EARLIER_CAP.draw_back(canvas)
		EARLIER_CAP.draw_front(canvas)
	else:
		draw_fabric(canvas)
	canvas.draw_set_transform(Vector2.ZERO)


static func draw_fabric(canvas: CanvasItem) -> void:
	canvas.draw_texture_rect(_texture(), CAP_RECT, false)


static func body_transform(pose: StringName, face: float, stride: float) -> Transform2D:
	var factor := 0.306 if pose == &"slash" else 0.280
	var angle := 0.0
	var offset := Vector2.ZERO
	if pose == &"run":
		angle = sin(stride * 2.0) * 0.07 * face
		offset.y = -roundf(absf(sin(stride)) * 3.0)
	return Transform2D(angle, Vector2(factor * face, factor), 0.0, offset)


static func head_transform(pose: StringName) -> Transform2D:
	var fit: Array = FIT[pose]
	var shift: Vector2 = fit[0]
	var pivot: Vector2 = ACTOR.FRAMES[pose][1]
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
