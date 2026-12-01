extends RefCounted
## Three reference frames for fitted clothing on the existing actor atlas.

const ACTOR := preload("res://art/actor_art.gd")
const FIT := {
	&"idle": {
		"head": Vector2(187, 205), "angle": 0.04,
		"vest": [Vector2(148, 251), Vector2(161, 250), Vector2(175, 260), Vector2(167, 279), Vector2(173, 295), Vector2(159, 306), Vector2(136, 296), Vector2(139, 276)],
		"boots": [
			[Vector2(93, 342), Vector2(115, 349), Vector2(111, 365), Vector2(121, 380), Vector2(73, 380), Vector2(81, 357)],
			[Vector2(204, 346), Vector2(225, 343), Vector2(240, 358), Vector2(260, 371), Vector2(258, 380), Vector2(207, 380)],
		],
	},
	&"run": {
		"head": Vector2(548, 218), "angle": 0.12,
		"vest": [Vector2(502, 254), Vector2(514, 258), Vector2(522, 273), Vector2(516, 288), Vector2(503, 301), Vector2(489, 304), Vector2(478, 293), Vector2(489, 278)],
		"boots": [
			[Vector2(396, 299), Vector2(424, 305), Vector2(431, 321), Vector2(415, 335), Vector2(378, 341), Vector2(378, 320)],
			[Vector2(525, 344), Vector2(548, 333), Vector2(561, 343), Vector2(583, 354), Vector2(575, 370), Vector2(551, 381), Vector2(539, 370)],
		],
	},
	&"slash": {
		"head": Vector2(481, 607), "angle": 0.08,
		"vest": [Vector2(445, 648), Vector2(463, 650), Vector2(469, 660), Vector2(461, 678), Vector2(462, 690), Vector2(450, 698), Vector2(421, 686), Vector2(429, 666)],
		"boots": [
			[Vector2(365, 725), Vector2(386, 729), Vector2(393, 746), Vector2(390, 760), Vector2(345, 763), Vector2(348, 747)],
			[Vector2(489, 729), Vector2(508, 724), Vector2(521, 735), Vector2(544, 748), Vector2(547, 763), Vector2(502, 763)],
		],
	},
}


static func draw(canvas: CanvasItem, pose: StringName, facing: float) -> void:
	var fit: Dictionary = FIT[pose]
	var pivot: Vector2 = ACTOR.FRAMES[pose][1]
	var scale := 0.306 if pose == &"slash" else 0.280
	var actor_scale := Vector2(facing, 1.0) * scale
	canvas.draw_set_transform(Vector2.ZERO, 0.0, actor_scale)
	ACTOR.draw_patch(canvas, PackedVector2Array(fit.vest), pivot, Color(0.76, 1.38, 1.40))
	for boot in fit.boots:
		ACTOR.draw_patch(canvas, PackedVector2Array(boot), pivot, Color(0.68, 1.08, 0.62))

	var head: Vector2 = (fit.head - pivot) * actor_scale
	canvas.draw_set_transform(head, fit.angle * facing, actor_scale)
	var crown := PackedVector2Array([
		Vector2(-46, -1), Vector2(-22, -22), Vector2(-15, -35), Vector2(10, -38),
		Vector2(27, -27), Vector2(49, -3), Vector2(40, 4), Vector2(-39, 5),
	])
	canvas.draw_colored_polygon(crown, Color("#352d38"))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-38, -4), Vector2(-17, -20), Vector2(-11, -32), Vector2(9, -34),
		Vector2(24, -25), Vector2(42, -5),
	]), Color("#a28060"))
	canvas.draw_polyline(PackedVector2Array([
		Vector2(-34, -4), Vector2(-12, -8), Vector2(13, -9), Vector2(39, -5),
	]), Color("#d9b58a"), 3.0)
	canvas.draw_line(Vector2(-13, -24), Vector2(17, -26), Color("#c4a481"), 3.0)
	canvas.draw_set_transform(Vector2.ZERO)
