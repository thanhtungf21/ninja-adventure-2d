extends RefCounted
## Sprite regions and attachment points for the painted forest actors.

const Atlas := preload("res://art/ninja_atlas.gd")
const Headwear := preload("res://art/ninja_headwear.gd")
const Outfit := preload("res://art/ninja_outfit.gd")
const RunCycle := preload("res://art/ninja_run.gd")
const ATLAS := Atlas.ATLAS
const WeaponArt := preload("res://art/weapon_art.gd")

const FRAMES := Atlas.FRAMES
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

static var _body_patches := {}


static func ninja(canvas: CanvasItem, weapon: ItemData, face: float, pose: StringName, stride: float,
		equipment: Equipment, crouched := false, scale := 2.0, origin := Vector2.ZERO,
		body_angle := 0.0, breath := 0.0, run_phase := -1.0, grounded_run := false) -> void:
	var pose_key := pose
	var angle := 0.0
	var offset := Vector2.ZERO
	var factor := 0.280
	match pose:
		&"run":
			if run_phase < 0.0:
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
	if pose == &"idle":
		compression *= 1.0 + breath * 0.023
	var visual_scale := factor * scale / 2.0
	var body := Transform2D(angle, Vector2(face, compression) * visual_scale, 0.0, origin + offset)
	var hat_style := Headwear.style_for(equipment.get_item(ItemData.Slot.HAT))
	var armor := equipment.get_item(ItemData.Slot.ARMOR)
	var boots := equipment.get_item(ItemData.Slot.BOOTS)
	if pose == &"run" and run_phase >= 0.0:
		if grounded_run:
			RunCycle.draw_grounded(canvas, body, hat_style, run_phase, armor, boots)
		else:
			RunCycle.draw(canvas, body, hat_style, run_phase, armor, boots)
		return

	canvas.draw_set_transform_matrix(body)
	var hide_sword := (weapon == null or loose) and not sword.is_empty()
	var hide_hair := hat_style > Headwear.Style.CLOTH_CAP
	if hide_sword or hide_hair:
		for remainder in body_patches(pose_key, hide_sword, hide_hair):
			draw_patch(canvas, remainder, pivot, Color.WHITE)
	else:
		canvas.draw_texture_rect_region(ATLAS, Rect2(region.position - pivot, region.size), region)
	if weapon != null and weapon.id == &"bamboo_sword" and not sword.is_empty():
		draw_patch(canvas, sword, pivot, Color("#adaf86") * Color(0.91, 1.45, 1.08, 1.0))

	Outfit.draw_bindings(canvas, pose_key, pivot, boots)
	Outfit.draw_vest(canvas, pose_key, pivot, armor)
	Headwear.draw_hat(canvas, hat_style, pose_key, body)
	if loose and GRIPS.has(pose_key):
		var grip: Vector2 = GRIPS[pose_key][0]
		WeaponArt.draw(canvas, weapon.id, body * (grip - pivot), GRIPS[pose_key][1] + angle * face, scale / 2.0, face)
	canvas.draw_set_transform(Vector2.ZERO)


static func body_patches(pose: StringName, hide_sword: bool, hide_hair: bool) -> Array[PackedVector2Array]:
	var key := [pose, hide_sword, hide_hair]
	if not _body_patches.has(key):
		var region: Rect2 = FRAMES[pose][0]
		var bounds := PackedVector2Array([region.position, Vector2(region.end.x, region.position.y),
			region.end, Vector2(region.position.x, region.end.y)])
		var patches: Array[PackedVector2Array] = [bounds]
		if hide_sword:
			patches = Geometry2D.clip_polygons(bounds, PackedVector2Array(FRAMES[pose][2]))
		if hide_hair:
			var clipped: Array[PackedVector2Array] = []
			for patch in patches:
				clipped.append_array(Headwear.with_hair_cut(patch, pose))
			patches = clipped
		_body_patches[key] = patches
	return _body_patches[key]


## True for weapons drawn as a loose sprite in the hand instead of the sword painted into the atlas.
static func uses_loose_sprite(weapon: ItemData) -> bool:
	if weapon == null or weapon.weapon == null:
		return false
	match weapon.weapon.type:
		WeaponProfile.Type.UNARMED: return false
		WeaponProfile.Type.SWORD: return weapon.id == &"gold_bamboo_sword"
		_: return true


static func draw_patch(canvas: CanvasItem, source: PackedVector2Array, pivot: Vector2, tint: Color) -> void:
	Atlas.draw_patch(canvas, source, pivot, tint)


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
