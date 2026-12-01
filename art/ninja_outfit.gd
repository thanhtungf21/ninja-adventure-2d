extends RefCounted
## Wearable fabric and bindings sampled from the painted silhouette of each pose.

const Atlas := preload("res://art/ninja_atlas.gd")
const VESTS := {
	&"idle": [148, 252, 162, 248, 176, 260, 164, 276, 167, 293, 157, 305, 136, 296, 140, 274],
	&"run": [499, 251, 516, 255, 523, 271, 519, 285, 504, 298, 486, 305, 478, 293, 489, 279],
	&"jump": [781, 207, 794, 211, 804, 227, 800, 245, 785, 263, 761, 264, 768, 249, 779, 236],
	&"crouch": [1065, 281, 1082, 282, 1102, 296, 1108, 313, 1097, 325, 1076, 321, 1075, 305, 1059, 304],
	&"wind": [165, 637, 187, 626, 198, 632, 201, 657, 194, 679, 167, 681, 153, 667, 151, 646],
	&"slash": [445, 647, 463, 649, 470, 658, 459, 678, 461, 690, 450, 698, 421, 686, 429, 666],
	&"guard": [784, 633, 795, 630, 807, 642, 794, 651, 800, 666, 795, 678, 769, 678, 763, 662, 770, 642],
	&"dash": [1108, 627, 1126, 625, 1144, 635, 1146, 653, 1136, 667, 1114, 675, 1095, 659, 1107, 649],
}
const BINDINGS := {
	&"idle": [Rect2(70, 342, 52, 39), Rect2(204, 343, 57, 38)],
	&"run": [Rect2(374, 298, 55, 45), Rect2(533, 335, 52, 50)],
	&"jump": [Rect2(723, 299, 48, 56), Rect2(791, 276, 43, 33)],
	&"crouch": [Rect2(981, 341, 58, 42), Rect2(1129, 344, 59, 39)],
	&"wind": [Rect2(74, 725, 50, 41), Rect2(215, 726, 54, 40)],
	&"slash": [Rect2(348, 725, 47, 40), Rect2(496, 724, 52, 41)],
	&"guard": [Rect2(702, 725, 51, 41), Rect2(827, 725, 58, 41)],
	&"dash": [Rect2(991, 675, 53, 46), Rect2(1092, 684, 34, 32)],
}

static var _vest_polygons := {}


static func draw_vest(canvas: CanvasItem, pose: StringName, pivot: Vector2, armor: ItemData) -> void:
	if armor == null:
		return
	if not _vest_polygons.has(pose):
		var coords: Array = VESTS[pose]
		var points := PackedVector2Array()
		for index in range(0, coords.size(), 2):
			points.append(Vector2(coords[index], coords[index + 1]))
		_vest_polygons[pose] = points
	Atlas.draw_patch(canvas, _vest_polygons[pose], pivot, Color(0.76, 1.38, 1.40))


static func draw_bindings(canvas: CanvasItem, pose: StringName, pivot: Vector2, boots: ItemData) -> void:
	if boots == null:
		return
	for region: Rect2 in BINDINGS[pose]:
		canvas.draw_texture_rect_region(Atlas.ATLAS, Rect2(region.position - pivot, region.size),
			region, boot_tint(boots))


static func boot_tint(boots: ItemData) -> Color:
	return Color(0.77, 1.02, 0.72) if boots != null else Color.WHITE
