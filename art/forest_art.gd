extends RefCounted
## Texture regions and silhouettes from the approved forest painting.

const REFERENCE := preload("res://art/forest_reference.png")
const PROPS := preload("res://art/forest_props.png")
const WATER_OFFSET := 66.0
const FOAM := Color("#c7e5ca")
const ROCK := Color("#263842")
const MOSS := Color("#9eae66")

const MEADOW := Rect2(0, 578, 1182, 74)
const SHELF := Rect2(805, 423, 168, 53)
const RIVER_BED := Rect2(318, 1205, 276, 125)
const LEFT_BANK := Rect2(0, 1102, 318, 228)
const RIGHT_BANK := Rect2(594, 1102, 588, 228)
const TREE := Rect2(0, 0, 280, 411)
const GATE := Rect2(683, 44, 548, 548)
const LANTERN := Rect2(172, 664, 282, 533)
const BOULDERS := Rect2(657, 728, 586, 436)

const LEFT_EDGE := [
	Vector2(0, 1102), Vector2(309, 1102), Vector2(317, 1113), Vector2(316, 1140),
	Vector2(303, 1150), Vector2(293, 1189), Vector2(280, 1199), Vector2(278, 1244),
	Vector2(263, 1270), Vector2(277, 1294), Vector2(292, 1330), Vector2(0, 1330),
]
const RIGHT_EDGE := [
	Vector2(608, 1102), Vector2(1182, 1102), Vector2(1182, 1330), Vector2(594, 1330),
	Vector2(594, 1308), Vector2(601, 1279), Vector2(616, 1250), Vector2(619, 1218),
	Vector2(625, 1187), Vector2(616, 1173), Vector2(605, 1167), Vector2(604, 1144),
	Vector2(594, 1136), Vector2(594, 1116),
]
const TREE_OUTLINE := [
	Vector2(0, 0), Vector2(279, 0), Vector2(235, 23), Vector2(215, 40),
	Vector2(189, 62), Vector2(157, 80), Vector2(133, 105), Vector2(112, 152),
	Vector2(89, 184), Vector2(75, 226), Vector2(59, 262), Vector2(42, 328),
	Vector2(38, 359), Vector2(9, 393), Vector2(0, 411),
]
static func paint_silhouette(canvas: CanvasItem, src: Rect2, dest: Rect2, outline: Array, tint := Color.WHITE) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for point: Vector2 in outline:
		points.append(dest.position + (point - src.position) * dest.size / src.size)
		uv.append(point / REFERENCE.get_size())
	canvas.draw_colored_polygon(points, tint, uv, REFERENCE)


static func tree(canvas: CanvasItem, at: Vector2, height: float, opacity := 1.0) -> void:
	var size := TREE.size * (height / TREE.size.y)
	paint_silhouette(canvas, TREE, Rect2(at - Vector2(0, height), size), TREE_OUTLINE, Color(1, 1, 1, opacity))


static func meadow(canvas: CanvasItem, area: Rect2) -> void:
	canvas.draw_rect(area, ROCK)
	canvas.draw_texture_rect_region(REFERENCE, Rect2(area.position, Vector2(area.size.x, 64)), MEADOW)


static func shelf(canvas: CanvasItem, area: Rect2) -> void:
	canvas.draw_texture_rect_region(REFERENCE, area, SHELF)
	canvas.draw_rect(Rect2(area.position, Vector2(area.size.x, 1)), MOSS)


static func bank(canvas: CanvasItem, at: Vector2, width: float, right: bool) -> void:
	var region := RIGHT_BANK if right else LEFT_BANK
	var size := Vector2(width, 205)
	var pos := at if right else at - Vector2(size.x, 0)
	paint_silhouette(canvas, region, Rect2(pos, size), RIGHT_EDGE if right else LEFT_EDGE)
	var x := pos.x + (11 if right else 0)
	var top_width := size.x - (11 if right else 8)
	canvas.draw_rect(Rect2(x, at.y, top_width, 1), MOSS)


static func water(canvas: CanvasItem, start: float, end: float, ground: float, elapsed: float) -> void:
	var surface := ground + WATER_OFFSET
	var width := end - start
	canvas.draw_texture_rect_region(REFERENCE, Rect2(start, surface, width, 158), RIVER_BED)
	for index in range(14):
		var length := 5.0 + (index % 4) * 4
		var x := start + 4 + fposmod(index * 53.0 + elapsed * (7.0 + index % 3), width - 8 - length)
		var y := surface + 10 + index * 17 % 126
		var alpha := (0.45 + 0.30 * sin(elapsed * 3 + index))
		canvas.draw_rect(Rect2(roundf(x), y, length, 1), Color(0.77, 0.87, 0.79, alpha))


static func wake(canvas: CanvasItem, feet: Vector2, surface: float, face: float, swimming: bool, elapsed: float) -> void:
	var depth := maxf(1.0, feet.y - surface - 28.0) if swimming else 0.0
	var at := Vector2(feet.x, surface + depth)
	var strength := 0.6 if swimming else 1.0
	for index in range(4):
		var back := -face * (8.0 + index * 9.0)
		var y := 1.0 + (index % 2) * 4.0
		canvas.draw_line(at + Vector2(back, y), at + Vector2(back - face * 13.0, y), Color(FOAM, strength * (0.86 - 0.17 * index)), 2.0)
	if not swimming:
		for index in range(5):
			var age := fposmod(elapsed * 8.0 + index * 0.21, 1.0)
			var point := at + Vector2(-face * (5.0 + age * 32.0), -sin(age * PI) * (4.0 + index * 2.0))
			canvas.draw_rect(Rect2(point.round(), Vector2(2, 2)), Color(FOAM, 1.0 - age))


static func boulders(canvas: CanvasItem, foot: Vector2, height: float, tint := Color.WHITE) -> void:
	var size := BOULDERS.size * (height / BOULDERS.size.y)
	canvas.draw_texture_rect_region(PROPS, Rect2(foot - Vector2(size.x * 0.5, size.y), size), BOULDERS, tint)


static func checkpoint(canvas: CanvasItem, foot: Vector2, active: bool, elapsed: float) -> void:
	var size := Vector2(72, 138)
	var area := Rect2(foot - Vector2(32, size.y), size)
	if active:
		var center := foot + Vector2(25, -91)
		var pulse := 1.0 + sin(elapsed * 2.0) * 0.1
		canvas.draw_circle(center, 21.0 * pulse, Color(0.96, 0.67, 0.35, 0.12))
		canvas.draw_circle(center, 14.0 * pulse, Color(0.96, 0.67, 0.35, 0.17))
	canvas.draw_texture_rect_region(PROPS, area, LANTERN, Color.WHITE if active else Color("#d2c4a6"))


static func gate(canvas: CanvasItem, foot: Vector2, active: bool) -> void:
	var area := Rect2(foot - Vector2(122, 266), Vector2(247, 269))
	canvas.draw_texture_rect_region(PROPS, area, GATE, Color.WHITE if active else Color("#bfd0c2"))
