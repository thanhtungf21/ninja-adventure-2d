extends RefCounted
## Sprite regions and attachment points for the painted forest actors.

const ATLAS := preload("res://art/forest_actors.png")
const WeaponArt := preload("res://art/weapon_art.gd")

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
## Hand position on the atlas and weapon angle (radians, 0 = pointing forward) for poses
## that show a weapon. Loose weapon sprites (art/weapon_art.gd) are placed here; poses
## missing from this table hide the weapon, as the painted sword does.
const GRIPS := {
	&"idle": [Vector2(208, 296), -0.42],
	&"jump": [Vector2(735, 242), 2.30],
	&"wind": [Vector2(137, 610), -2.51],
	&"slash": [Vector2(512, 670), -0.24],
	&"guard": [Vector2(840, 643), -1.24],
}
const MUSHROOM_IDLE := Rect2(54, 946, 217, 159)
const MUSHROOM_READY := Rect2(355, 1001, 224, 103)
const BEETLE_IDLE := Rect2(653, 981, 234, 124)
const BEETLE_READY := Rect2(965, 996, 249, 108)


static func ninja(canvas: CanvasItem, weapon: ItemData, face: float, pose: StringName, stride: float, equipment: Equipment, crouched := false, scale := 2.0, origin := Vector2.ZERO, body_angle := 0.0) -> void:
	var pose_key := pose
	var angle := 0.0
	var offset := Vector2.ZERO
	var factor := 0.280
	match pose:
		&"run":
			angle = sin(stride * 2.0) * 0.07 * face
			offset.y = -roundf(absf(sin(stride)) * 3.0)
		&"fall":
			pose_key = &"jump"
			angle = 0.18 * face
		&"recover":
			pose_key = &"idle"
			angle = 0.065 * face
		&"hurt":
			pose_key = &"idle"
			angle = -0.22 * face
		&"dash":
			factor = 0.365
			offset.y = -5
		&"slash", &"thrust":
			pose_key = &"slash"
			factor = 0.306

	angle += body_angle
	var frame: Array = FRAMES[pose_key]
	var region: Rect2 = frame[0]
	var pivot: Vector2 = frame[1]
	var sword: PackedVector2Array = PackedVector2Array(frame[2])
	var loose := uses_loose_sprite(weapon)
	var compression := 0.68 if crouched and pose_key != &"crouch" else 1.0
	var visual_scale := factor * scale / 2.0
	canvas.draw_set_transform(origin + offset, angle, Vector2(visual_scale * face, visual_scale * compression))
	if (weapon == null or loose) and not sword.is_empty():
		var bounds := PackedVector2Array([
			region.position, Vector2(region.end.x, region.position.y), region.end,
			Vector2(region.position.x, region.end.y),
		])
		for remainder in Geometry2D.clip_polygons(bounds, sword):
			draw_patch(canvas, remainder, pivot, Color.WHITE)
	else:
		canvas.draw_texture_rect_region(ATLAS, Rect2(region.position - pivot, region.size), region)
		if weapon != null and weapon.id == &"bamboo_sword" and not sword.is_empty():
			draw_patch(canvas, sword, pivot, Color("#adaf86") * Color(0.91, 1.45, 1.08, 1.0))

	if loose and GRIPS.has(pose_key):
		var grip: Vector2 = GRIPS[pose_key][0]
		var local := (grip - pivot) * Vector2(visual_scale * face, visual_scale * compression)
		var hand := origin + offset + local.rotated(angle)
		WeaponArt.draw(canvas, weapon.id, hand, GRIPS[pose_key][1] + angle * face, scale / 2.0, face)
		canvas.draw_set_transform(origin + offset, angle, Vector2(visual_scale * face, visual_scale * compression))

	var boots := equipment.get_item(ItemData.Slot.BOOTS)
	if boots != null:
		var foot_band := Rect2(region.position.x, minf(pivot.y - 17, region.end.y), region.size.x, minf(17, pivot.y - region.position.y))
		canvas.draw_texture_rect_region(ATLAS, Rect2(foot_band.position - pivot, foot_band.size), foot_band, Color(0.73, 1.20, 0.67))
	var armor := equipment.get_item(ItemData.Slot.ARMOR)
	if armor != null:
		var clasp := pivot + Vector2(15, -(pivot.y - region.position.y) * 0.44)
		canvas.draw_rect(Rect2(clasp - pivot, Vector2(12, 7)), armor.color.darkened(0.25))
		canvas.draw_rect(Rect2(clasp - pivot, Vector2(8, 2)), armor.color.lightened(0.3))
	var hat := equipment.get_item(ItemData.Slot.HAT)
	if hat != null:
		draw_hat(canvas, hat.color, region, pivot, pose_key)
	canvas.draw_set_transform(Vector2.ZERO)


## True for weapons drawn as a loose sprite in the hand instead of the sword painted into the atlas.
static func uses_loose_sprite(weapon: ItemData) -> bool:
	if weapon == null or weapon.weapon == null:
		return false
	match weapon.weapon.type:
		WeaponProfile.Type.UNARMED: return false
		WeaponProfile.Type.SWORD: return weapon.id == &"gold_bamboo_sword"
		_: return true


static func draw_patch(canvas: CanvasItem, source: PackedVector2Array, pivot: Vector2, tint: Color) -> void:
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for point in source:
		points.append(point - pivot)
		uv.append(point / ATLAS.get_size())
	canvas.draw_colored_polygon(points, tint, uv, ATLAS)


static func draw_hat(canvas: CanvasItem, color: Color, region: Rect2, pivot: Vector2, pose: StringName) -> void:
	var high := region.position.y + 38.0
	var left := pivot.x + 6 if pose != &"dash" else pivot.x + 12
	var tip := Vector2(left, high) - pivot
	var outline := PackedVector2Array([tip + Vector2(-46, 36), tip - Vector2(23, 4), tip + Vector2(18, -5), tip + Vector2(49, 36), tip + Vector2(49, 46), tip + Vector2(-46, 46)])
	var brim := PackedVector2Array([tip + Vector2(-40, 36), tip + Vector2(-18, 1), tip + Vector2(17, 0), tip + Vector2(43, 36)])
	canvas.draw_colored_polygon(outline, Color("#313344"))
	canvas.draw_colored_polygon(brim, color.darkened(0.18))
	canvas.draw_line(tip + Vector2(-42, 39), tip + Vector2(44, 39), color.lightened(0.18), 6)


static func mushroom(canvas: CanvasItem, face: float, phase: int, motion: float, flash: float, tint := Color.WHITE) -> void:
	var staged := phase == Enemy.Phase.WINDUP or phase == Enemy.Phase.RECOVER
	var rect := MUSHROOM_READY if staged else MUSHROOM_IDLE
	var lift := -3.0 if phase == Enemy.Phase.ATTACK else -roundf(absf(sin(motion)) * 2)
	var base := Vector2(rect.get_center().x, 1096)
	var stretch := Vector2(0.345, 0.405 if staged else 0.345)
	canvas.draw_set_transform(Vector2(0, lift), 0.025 * sin(motion) * face, Vector2(face, 1))
	canvas.draw_texture_rect_region(ATLAS, Rect2((rect.position - base) * stretch, rect.size * stretch), rect, flash_tint(flash) * tint)
	canvas.draw_set_transform(Vector2.ZERO)


static func beetle(canvas: CanvasItem, face: float, phase: int, motion: float, flash: float, tint := Color.WHITE) -> void:
	var staged := phase == Enemy.Phase.WINDUP or phase == Enemy.Phase.ATTACK or phase == Enemy.Phase.RECOVER
	var rect := BEETLE_READY if staged else BEETLE_IDLE
	var lift := 0.0 if staged else -roundf(absf(sin(motion)) * 2)
	var base := Vector2(rect.get_center().x, 1096)
	var stretch := Vector2(0.365, 0.365)
	canvas.draw_set_transform(Vector2(0, lift), 0.02 * sin(motion) * face if not staged else 0.0, Vector2(-face, 1))
	canvas.draw_texture_rect_region(ATLAS, Rect2((rect.position - base) * stretch, rect.size * stretch), rect, flash_tint(flash) * tint)
	canvas.draw_set_transform(Vector2.ZERO)


static func flash_tint(flash: float) -> Color:
	return Color(1.45, 1.31, 1.18) if flash > 0 else Color.WHITE
