extends RefCounted
## The fitted cap is painted in the same pixel coordinates as the head atlas.

const OUTLINE := Color("#292532")
const SHADOW := Color("#4d435d")
const MID := Color("#6d5f82")
const LIGHT := Color("#8c7d9a")
const SEAM := Color("#b5a3bc")


static func draw_back(canvas: CanvasItem) -> void:
	_patch(canvas, OUTLINE, [Vector2(161, 183), Vector2(165, 187),
		Vector2(160, 203), Vector2(157, 211), Vector2(151, 207), Vector2(152, 197)])
	_patch(canvas, SHADOW, [Vector2(161, 190), Vector2(157, 203),
		Vector2(154, 205), Vector2(155, 197)])


static func draw_front(canvas: CanvasItem) -> void:
	_patch(canvas, OUTLINE, [
		Vector2(152, 199), Vector2(156, 190), Vector2(165, 178), Vector2(178, 171),
		Vector2(192, 169), Vector2(204, 172), Vector2(218, 181), Vector2(226, 191),
		Vector2(227, 197), Vector2(233, 201), Vector2(233, 206), Vector2(225, 209),
		Vector2(213, 207), Vector2(200, 205), Vector2(183, 206), Vector2(168, 211),
		Vector2(157, 212), Vector2(152, 208),
	])
	_patch(canvas, MID, [
		Vector2(156, 199), Vector2(160, 190), Vector2(168, 181), Vector2(180, 175),
		Vector2(192, 173), Vector2(203, 176), Vector2(215, 183), Vector2(222, 192),
		Vector2(224, 197), Vector2(207, 196), Vector2(187, 198), Vector2(169, 203),
		Vector2(157, 206),
	])
	_patch(canvas, SHADOW, [
		Vector2(160, 191), Vector2(168, 186), Vector2(168, 197), Vector2(185, 192),
		Vector2(203, 190), Vector2(219, 191), Vector2(224, 197), Vector2(206, 199),
		Vector2(186, 201), Vector2(169, 205), Vector2(157, 207), Vector2(156, 201),
	])
	_patch(canvas, LIGHT, [
		Vector2(166, 187), Vector2(177, 179), Vector2(191, 175), Vector2(201, 178),
		Vector2(210, 184), Vector2(204, 183), Vector2(190, 181), Vector2(179, 184),
		Vector2(172, 189),
	])
	_patch(canvas, LIGHT, [
		Vector2(156, 205), Vector2(169, 201), Vector2(186, 197), Vector2(204, 196),
		Vector2(222, 198), Vector2(229, 202), Vector2(229, 204), Vector2(223, 206),
		Vector2(205, 202), Vector2(186, 203), Vector2(169, 207), Vector2(157, 209),
	])
	_patch(canvas, MID, [
		Vector2(157, 207), Vector2(170, 204), Vector2(187, 201), Vector2(205, 200),
		Vector2(226, 204), Vector2(222, 206), Vector2(205, 203), Vector2(187, 204),
		Vector2(170, 208), Vector2(159, 209),
	])
	canvas.draw_rect(Rect2(183, 200, 4, 2), SEAM)
	canvas.draw_rect(Rect2(191, 198, 4, 2), SEAM)
	canvas.draw_rect(Rect2(200, 198, 4, 2), SEAM)


static func _patch(canvas: CanvasItem, color: Color, points: Array[Vector2]) -> void:
	canvas.draw_colored_polygon(PackedVector2Array(points), color)
