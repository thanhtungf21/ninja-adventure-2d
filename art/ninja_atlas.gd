extends RefCounted
## Painted ninja poses and textured geometry in atlas coordinates.

const ATLAS := preload("res://art/forest_actors.png")

# Each frame has a source rectangle, foot pivot and optional sword clipping polygon.
const FRAMES := {
	&"idle": [Rect2(26, 142, 291, 244), Vector2(166, 379), [
		Vector2(218, 270), Vector2(293, 237), Vector2(325, 235),
		Vector2(325, 274), Vector2(239, 302), Vector2(221, 300),
	]],
	&"run": [Rect2(346, 156, 248, 231), Vector2(469, 379), []],
	&"jump": [Rect2(640, 107, 250, 255), Vector2(772, 353), [
		Vector2(630, 295), Vector2(686, 248), Vector2(712, 233),
		Vector2(725, 249), Vector2(696, 283), Vector2(671, 328), Vector2(630, 329),
	]],
	&"crouch": [Rect2(949, 192, 245, 195), Vector2(1093, 379), []],
	&"wind": [Rect2(25, 522, 251, 249), Vector2(166, 764), [
		Vector2(17, 535), Vector2(66, 536), Vector2(110, 561),
		Vector2(150, 596), Vector2(128, 619), Vector2(104, 610),
		Vector2(60, 581), Vector2(17, 581),
	]],
	&"slash": [Rect2(304, 552, 322, 218), Vector2(457, 762), [
		Vector2(493, 641), Vector2(542, 627), Vector2(634, 625),
		Vector2(634, 669), Vector2(533, 685), Vector2(495, 680),
	]],
	&"guard": [Rect2(636, 520, 266, 251), Vector2(775, 764), [
		Vector2(841, 515), Vector2(894, 515), Vector2(899, 566),
		Vector2(858, 641), Vector2(823, 639), Vector2(827, 615),
	]],
	&"dash": [Rect2(973, 542, 244, 183), Vector2(1100, 728), []],
}


static func draw_patch(canvas: CanvasItem, source: PackedVector2Array, pivot: Vector2, tint: Color) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for point in source:
		points.append(point - pivot)
		uv.append(point / ATLAS.get_size())
	canvas.draw_colored_polygon(points, tint, uv, ATLAS)
