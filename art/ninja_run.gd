extends RefCounted
## Distance-driven run cycle using parts from the painted Forest sprite.

const ACTOR := preload("res://art/ninja_atlas.gd")
const OUTFIT := preload("res://art/ninja_outfit.gd")
const HEADWEAR := preload("res://art/ninja_headwear.gd")
const RUN_CYCLE_DISTANCE := 76.0
const RUN_PIVOT := Vector2(469, 379)
const RUN_TORSO := [
	Vector2(346, 156), Vector2(594, 156), Vector2(594, 299), Vector2(526, 302),
	Vector2(514, 310), Vector2(499, 321), Vector2(478, 324), Vector2(463, 311),
	Vector2(445, 299), Vector2(445, 270), Vector2(457, 266), Vector2(457, 221), Vector2(346, 221),
]
const HIP := Vector2(179, 309)
const KNEE := Vector2(196, 334)
const ANKLE := Vector2(214, 357)
const THIGH := [
	Vector2(163, 306), Vector2(188, 302), Vector2(211, 314), Vector2(218, 330),
	Vector2(211, 344), Vector2(187, 346), Vector2(170, 331),
]
const SHIN := [
	Vector2(184, 329), Vector2(206, 325), Vector2(218, 341), Vector2(227, 350),
	Vector2(204, 367), Vector2(199, 355),
]
const BOOT := [
	Vector2(209, 354), Vector2(230, 354), Vector2(232, 359), Vector2(257, 366),
	Vector2(261, 381), Vector2(204, 381), Vector2(204, 365),
]
const REAR_SHADE := Color(0.76, 0.82, 0.89)
const WAIST := Vector2(478, 308)
const GROUND_POSES := [0, 0, 1, 1, 1, 2]
# Plant, push and switch for the leading foot, followed by the opposite foot.
const GROUND_FEET := [
	Vector3(523, 355, 0.0), Vector3(461, 355, 0.08), Vector3(503, 331, -0.14),
	Vector3(447, 341, 0.30), Vector3(490, 326, 0.10), Vector3(442, 354, 0.16),
]
const GROUND_HEIGHT := [4.0, -1.0, 1.0]
const GROUND_TILT := [-0.14, -0.05, -0.10]
const SCARF_PATCH := [
	Vector2(346, 221), Vector2(459, 221), Vector2(459, 267), Vector2(346, 267),
]

static var _covered_torso: Array[PackedVector2Array] = []


static func draw(canvas: CanvasItem, body: Transform2D, style: int, phase: float,
		armor: ItemData, boots: ItemData) -> void:
	var bob := -sin(phase * TAU * 2.0) * 3.0
	var hip := WAIST + Vector2(0, bob)
	_leg(canvas, body, hip - Vector2(3, 0), fposmod(phase + 0.5, 1.0), REAR_SHADE, boots)
	_leg(canvas, body, hip + Vector2(3, 0), phase, Color.WHITE, boots)

	var tilt := 0.025 * sin(phase * TAU * 2.0)
	var upper := _upper_transform(body, hip, tilt)
	canvas.draw_set_transform_matrix(upper)
	_scarf(canvas, phase)
	_draw_upper(canvas, upper, style, armor)


static func draw_grounded(canvas: CanvasItem, body: Transform2D, style: int, phase: float,
		armor: ItemData, boots: ItemData) -> void:
	# Each half-cycle holds one set of poses. The legs swap roles on the other half.
	var step_length := GROUND_POSES.size()
	var beat := floori(fposmod(phase, 1.0) * step_length * 2)
	var stage: int = GROUND_POSES[beat % step_length]
	var near_foot := stage if beat < step_length else stage + 3
	var far_foot := stage + 3 if beat < step_length else stage
	var hip := WAIST + Vector2(0, GROUND_HEIGHT[stage])
	_ground_leg(canvas, body, hip - Vector2(3, 0), GROUND_FEET[far_foot], REAR_SHADE, boots)
	_ground_leg(canvas, body, hip + Vector2(3, 0), GROUND_FEET[near_foot], Color.WHITE, boots)

	var upper := _upper_transform(body, hip, GROUND_TILT[stage])
	var scarf_root := Vector2(457, 243) - RUN_PIVOT
	var scarf := Transform2D(-0.12 if stage == 0 else -0.04, Vector2(0.84, 1.0), 0.0, Vector2.ZERO)
	scarf.origin = scarf_root - scarf * scarf_root
	canvas.draw_set_transform_matrix(upper * scarf)
	ACTOR.draw_patch(canvas, PackedVector2Array(SCARF_PATCH), RUN_PIVOT, Color.WHITE)
	canvas.draw_set_transform_matrix(upper)
	_draw_upper(canvas, upper, style, armor)


static func _upper_transform(body: Transform2D, hip: Vector2, tilt: float) -> Transform2D:
	var waist := WAIST - RUN_PIVOT
	return body * Transform2D(tilt, hip - RUN_PIVOT - waist.rotated(tilt))


static func _draw_upper(canvas: CanvasItem, upper: Transform2D, style: int, armor: ItemData) -> void:
	if style <= HEADWEAR.Style.CLOTH_CAP:
		ACTOR.draw_patch(canvas, PackedVector2Array(RUN_TORSO), RUN_PIVOT, Color.WHITE)
	else:
		if _covered_torso.is_empty():
			_covered_torso = HEADWEAR.with_hair_cut(PackedVector2Array(RUN_TORSO), &"run")
		for area in _covered_torso:
			ACTOR.draw_patch(canvas, area, RUN_PIVOT, Color.WHITE)
	OUTFIT.draw_vest(canvas, &"run", RUN_PIVOT, armor)
	HEADWEAR.draw_hat(canvas, style, &"run", upper)
	canvas.draw_set_transform(Vector2.ZERO)


static func _leg(canvas: CanvasItem, body: Transform2D, hip: Vector2, phase: float, tint: Color, boots: ItemData) -> void:
	const CONTACT_END := 0.51
	var ankle := Vector2(lerpf(550.0, 414.0, clampf(phase / CONTACT_END, 0, 1)), 361.0)
	var boot_angle := 0.0
	if phase > CONTACT_END:
		var swing := inverse_lerp(CONTACT_END, 1.0, phase)
		ankle.x = lerpf(414.0, 550.0, smoothstep(0.0, 1.0, swing))
		ankle.y -= sin(swing * PI) * 50.0
		boot_angle = sin(swing * TAU) * 0.25
	var knee := hip.lerp(ankle, 0.51) + Vector2(18.0, -8.0)
	_draw_leg(canvas, body, hip, knee, ankle, boot_angle, tint, boots)


static func _ground_leg(canvas: CanvasItem, body: Transform2D, hip: Vector2, foot: Vector3,
		tint: Color, boots: ItemData) -> void:
	var ankle := Vector2(foot.x, foot.y)
	var knee := hip.lerp(ankle, 0.5) + Vector2(14.0 + (355.0 - ankle.y) * 0.20, -8.0)
	_draw_leg(canvas, body, hip, knee, ankle, foot.z, tint, boots)


static func _draw_leg(canvas: CanvasItem, body: Transform2D, hip: Vector2, knee: Vector2,
		ankle: Vector2, boot_angle: float, tint: Color, boots: ItemData) -> void:
	_segment(canvas, body, THIGH, HIP, KNEE, hip, knee, tint)
	_segment(canvas, body, SHIN, KNEE, ANKLE, knee, ankle, tint)
	canvas.draw_set_transform_matrix(body * Transform2D(boot_angle, ankle - RUN_PIVOT))
	ACTOR.draw_patch(canvas, PackedVector2Array(BOOT), ANKLE, tint * OUTFIT.boot_tint(boots))


static func _segment(canvas: CanvasItem, body: Transform2D, patch: Array, from: Vector2, to: Vector2,
		start: Vector2, end: Vector2, tint: Color) -> void:
	var source := to - from
	var direction := end - start
	var length_ratio := clampf(direction.length() / source.length(), 0.55, 1.85)
	var along_target := Transform2D(direction.angle(), Vector2(length_ratio, 1.0), 0.0, start - RUN_PIVOT)
	var along_source := Transform2D(-source.angle(), Vector2.ZERO)
	canvas.draw_set_transform_matrix(body * along_target * along_source)
	ACTOR.draw_patch(canvas, PackedVector2Array(patch), from, tint)


static func _scarf(canvas: CanvasItem, phase: float) -> void:
	const EDGES := [346.0, 376.0, 406.0, 434.0, 457.0]
	for band in range(EDGES.size() - 1):
		var left: float = EDGES[band]
		var right: float = EDGES[band + 1]
		var source := [Vector2(left, 221), Vector2(right, 221), Vector2(right, 266), Vector2(left, 266)]
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		for point: Vector2 in source:
			var tail := (457.0 - point.x) / 111.0
			var sway := sin(phase * TAU * 2.0 - tail * 2.4) * tail * 9.0
			points.append(point - RUN_PIVOT + Vector2(0, sway))
			uvs.append(point / ACTOR.ATLAS.get_size())
		canvas.draw_colored_polygon(points, Color.WHITE, uvs, ACTOR.ATLAS)
