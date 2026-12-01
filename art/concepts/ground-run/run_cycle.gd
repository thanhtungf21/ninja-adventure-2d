extends RefCounted
## Grounded run study for the existing painted ninja rig.

const ACTOR := preload("res://art/actor_art.gd")
const RIG := ACTOR.RunCycle
const ATLAS := ACTOR.Atlas
const CONTACT := 0.43
const BODY_SCALE := 0.280
const TRAVEL := RIG.RUN_CYCLE_DISTANCE / BODY_SCALE
const LAND_X := 532.0
const TOE_OFF_X := LAND_X - TRAVEL * CONTACT
const ANKLE_Y := RIG.RUN_PIVOT.y - (381.0 - RIG.ANKLE.y)

static var _covered_torso: Array[PackedVector2Array] = []


static func draw(canvas: CanvasItem, equipment: Equipment, face: float, phase: float,
		pace: float) -> void:
	var body := Transform2D(0.0, Vector2(face, 1.0) * BODY_SCALE, 0.0, Vector2.ZERO)
	var boots := equipment.get_item(ItemData.Slot.BOOTS)
	var armor := equipment.get_item(ItemData.Slot.ARMOR)
	var style := ACTOR.Headwear.style_for(equipment.get_item(ItemData.Slot.HAT))
	var step := fposmod(phase * 2.0, 1.0)
	# Hips sink just after contact and rise after push-off, while the planted foot stays still.
	var bob := cos((step - 0.16) * TAU) * lerpf(3.0, 8.0, pace)
	var hip := Vector2(478.0, 308.0 + bob)
	_leg(canvas, body, hip - Vector2(3, 0), fposmod(phase + 0.5, 1.0), RIG.REAR_SHADE, boots, pace)
	_leg(canvas, body, hip + Vector2(3, 0), phase, Color.WHITE, boots, pace)

	var lean := lerpf(0.016, 0.070, pace) + sin(step * TAU) * 0.015
	var waist := Vector2(478.0, 308.0) - RIG.RUN_PIVOT
	var upper := body * Transform2D(lean, hip - RIG.RUN_PIVOT - waist.rotated(lean))
	canvas.draw_set_transform_matrix(upper)
	_scarf(canvas, step, pace)
	if style <= ACTOR.Headwear.Style.CLOTH_CAP:
		ATLAS.draw_patch(canvas, PackedVector2Array(RIG.RUN_TORSO), RIG.RUN_PIVOT, Color.WHITE)
	else:
		if _covered_torso.is_empty():
			_covered_torso = ACTOR.Headwear.with_hair_cut(PackedVector2Array(RIG.RUN_TORSO), &"run")
		for patch in _covered_torso:
			ATLAS.draw_patch(canvas, patch, RIG.RUN_PIVOT, Color.WHITE)
	ACTOR.Outfit.draw_vest(canvas, &"run", RIG.RUN_PIVOT, armor)
	ACTOR.Headwear.draw_hat(canvas, style, &"run", upper)
	canvas.draw_set_transform(Vector2.ZERO)


static func ankle_at(phase: float, pace: float) -> Vector2:
	if phase <= CONTACT:
		return Vector2(LAND_X - phase * TRAVEL, ANKLE_Y)
	var swing := inverse_lerp(CONTACT, 1.0, phase)
	var forward := smoothstep(0.0, 1.0, swing)
	var carry := -TRAVEL * (1.0 - CONTACT) * swing * (1.0 - swing) * (1.0 - 2.0 * swing)
	var arc := sin(swing * PI) + 0.17 * sin(swing * TAU)
	var lift := arc * lerpf(27.0, 42.0, pace)
	return Vector2(lerpf(TOE_OFF_X, LAND_X, forward) + carry, ANKLE_Y - lift)


static func _leg(canvas: CanvasItem, body: Transform2D, hip: Vector2, phase: float,
		tint: Color, boots: ItemData, pace: float) -> void:
	var ankle := ankle_at(phase, pace)
	var reach := hip.distance_to(ankle)
	var bend := lerpf(33.0, 10.0, smoothstep(35.0, 90.0, reach))
	var knee := hip.lerp(ankle, 0.49) + Vector2(bend, -8.0)
	RIG._segment(canvas, body, RIG.THIGH, RIG.HIP, RIG.KNEE, hip, knee, tint)
	RIG._segment(canvas, body, RIG.SHIN, RIG.KNEE, RIG.ANKLE, knee, ankle, tint)
	var swing := clampf(inverse_lerp(CONTACT, 1.0, phase), 0.0, 1.0)
	var boot_angle := sin(swing * TAU) * 0.33
	canvas.draw_set_transform_matrix(body * Transform2D(boot_angle, ankle - RIG.RUN_PIVOT))
	ATLAS.draw_patch(canvas, PackedVector2Array(RIG.BOOT), RIG.ANKLE, tint * ACTOR.Outfit.boot_tint(boots))


static func _scarf(canvas: CanvasItem, step: float, pace: float) -> void:
	const EDGES := [346.0, 376.0, 406.0, 434.0, 457.0]
	for band in range(EDGES.size() - 1):
		var left: float = EDGES[band]
		var right: float = EDGES[band + 1]
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		for point: Vector2 in [Vector2(left, 221), Vector2(right, 221), Vector2(right, 267), Vector2(left, 267)]:
			var tail := (457.0 - point.x) / 111.0
			var lag := sin(step * TAU - tail * 3.0 - 0.6) * tail * lerpf(4.0, 12.0, pace)
			points.append(point - RIG.RUN_PIVOT + Vector2(0, lag + tail * (1.0 - pace) * 10.0))
			uvs.append(point / ATLAS.ATLAS.get_size())
		canvas.draw_colored_polygon(points, Color.WHITE, uvs, ATLAS.ATLAS)
