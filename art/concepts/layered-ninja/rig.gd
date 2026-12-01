extends RefCounted
## The same pose drives the base body, clothes, armor and equipment.

const ACTOR := preload("res://art/actor_art.gd")
const CLOTH_HAT := preload("res://art/concepts/layered-ninja/cloth_hat.gd")
const WEAPON := preload("res://art/weapon_art.gd")
const HEAD := Rect2(94, 142, 138, 106)
const HEAD_OUTLINE := [
	Vector2(94, 142), Vector2(231, 142), Vector2(232, 227), Vector2(215, 249),
	Vector2(174, 249), Vector2(155, 232), Vector2(132, 225), Vector2(94, 218),
]
const HEAD_WITH_CAP := [
	Vector2(94, 142), Vector2(167, 142), Vector2(166, 176), Vector2(160, 190),
	Vector2(157, 203), Vector2(170, 203), Vector2(191, 197), Vector2(212, 195),
	Vector2(230, 198), Vector2(232, 215), Vector2(232, 227), Vector2(215, 249),
	Vector2(174, 249), Vector2(155, 232), Vector2(132, 225), Vector2(94, 218),
]
const INK := Color("#302b36")
const SKIN := Color("#ce9065")
const LIGHT := Color("#edb683")
const SHADOW := Color("#9d624c")
const LINEN := Color("#a1a073")
const LEATHER := Color("#574139")
const SASH := Color("#a85e47")
const STEEL := Color("#709598")
const RIM := Color("#b1c4ae")

enum Joint { HIP, CHEST, REAR_ELBOW, REAR_HAND, ELBOW, HAND, REAR_KNEE, REAR_HEEL, KNEE, HEEL }
enum HatStyle { HELMET, CLOTH }

# Joint positions in a 2D side-view pose, relative to the ground pivot.
const IDLE := [Vector2(0, -16), Vector2(1, -26), Vector2(-4, -21), Vector2(0, -18),
	Vector2(5, -21), Vector2(9, -20), Vector2(-6, -9), Vector2(-8, -1), Vector2(6, -9), Vector2(8, -1)]
const RUN_A := [Vector2(0, -15), Vector2(4, -24), Vector2(-3, -22), Vector2(-6, -18),
	Vector2(7, -18), Vector2(11, -21), Vector2(-7, -10), Vector2(-12, -12), Vector2(8, -10), Vector2(10, -1)]
const RUN_PASS_A := [Vector2(0, -17), Vector2(4, -26), Vector2(0, -21), Vector2(2, -18),
	Vector2(6, -20), Vector2(10, -20), Vector2(2, -13), Vector2(-6, -11), Vector2(3, -10), Vector2(1, -1)]
const RUN_B := [Vector2(0, -16), Vector2(5, -25), Vector2(4, -20), Vector2(9, -18),
	Vector2(0, -19), Vector2(-4, -16), Vector2(6, -9), Vector2(9, -7), Vector2(-3, -9), Vector2(-8, -1)]
const RUN_PASS_B := [Vector2(0, -17), Vector2(4, -26), Vector2(2, -20), Vector2(6, -19),
	Vector2(3, -19), Vector2(4, -16), Vector2(3, -10), Vector2(0, -1), Vector2(2, -13), Vector2(-5, -11)]
const WIND := [Vector2(-2, -15), Vector2(-2, -25), Vector2(-8, -23), Vector2(-12, -27),
	Vector2(0, -20), Vector2(-5, -26), Vector2(-7, -8), Vector2(-10, -1), Vector2(5, -10), Vector2(7, -1)]
const STRIKE := [Vector2(0, -14), Vector2(5, -23), Vector2(0, -19), Vector2(-4, -17),
	Vector2(10, -20), Vector2(17, -20), Vector2(-6, -8), Vector2(-10, -1), Vector2(10, -8), Vector2(12, -1)]
const RECOVER := [Vector2(0, -15), Vector2(3, -24), Vector2(-1, -20), Vector2(-3, -17),
	Vector2(7, -19), Vector2(12, -18), Vector2(-5, -8), Vector2(-8, -1), Vector2(7, -8), Vector2(9, -1)]
const RUN_KEYS := [
	[0.0, RUN_A, -0.25], [0.25, RUN_PASS_A, -0.74], [0.5, RUN_B, -2.30],
	[0.75, RUN_PASS_B, -1.15], [1.0, RUN_A, -0.25],
]
const SLASH_KEYS := [
	[0.0, IDLE, -0.30], [0.27, WIND, -2.40], [0.42, STRIKE, -0.10],
	[0.62, RECOVER, 0.35], [1.0, IDLE, -0.30],
]


static func draw(canvas: CanvasItem, motion: StringName, phase: float, facing: float, layers: int,
		hat_style := HatStyle.CLOTH) -> void:
	var a := IDLE
	var b := IDLE
	var blend := 0.0
	var weapon_angle := -0.30
	if motion != &"idle":
		var keys := RUN_KEYS if motion == &"run" else SLASH_KEYS
		for index in range(1, keys.size()):
			var next: Array = keys[index]
			if phase <= next[0]:
				var previous: Array = keys[index - 1]
				a = previous[1]
				b = next[1]
				blend = smoothstep(previous[0], next[0], phase)
				weapon_angle = lerpf(previous[2], next[2], blend)
				break
	var pose: Array[Vector2] = []
	for index in range(a.size()):
		pose.append(a[index].lerp(b[index], blend).round())
	if motion == &"idle":
		var breath := 0.5 - cos(phase * TAU) * 0.5
		pose[Joint.HIP] += Vector2(0.2, -0.4) * breath
		pose[Joint.CHEST] += Vector2(0.5, -1.65) * breath
		for joint in [Joint.REAR_ELBOW, Joint.REAR_HAND, Joint.ELBOW, Joint.HAND]:
			pose[joint] += Vector2(0.25, -0.75) * breath
		weapon_angle -= 0.07 * breath

	var mirror := Transform2D(0.0, Vector2(facing, 1.0) * 1.55, 0.0, Vector2.ZERO)
	canvas.draw_set_transform_matrix(mirror)
	_leg(canvas, pose[Joint.HIP], pose[Joint.REAR_KNEE], pose[Joint.REAR_HEEL], SHADOW, layers >= 3)
	_arm(canvas, pose[Joint.CHEST], pose[Joint.REAR_ELBOW], pose[Joint.REAR_HAND], SHADOW)
	_leg(canvas, pose[Joint.HIP], pose[Joint.KNEE], pose[Joint.HEEL], SKIN, layers >= 3)

	var hip := pose[Joint.HIP]
	var chest := pose[Joint.CHEST]
	var lean := Vector2.UP.angle_to(chest - hip)
	canvas.draw_set_transform_matrix(mirror * Transform2D(lean, hip))
	_sash_tail(canvas, sin(phase * TAU), motion == &"run")
	_torso(canvas, layers >= 1)
	var head_frame := mirror * Transform2D(lean * 0.32, chest + Vector2(2, -3))
	var atlas_scale := Vector2(29, 23) / HEAD.size
	var atlas_origin := Vector2(-17, -15) - HEAD.position * atlas_scale
	var atlas_transform := Transform2D(0.0, atlas_scale, 0.0, atlas_origin)
	canvas.draw_set_transform_matrix(head_frame * atlas_transform)
	if layers >= 2 and hat_style == HatStyle.CLOTH:
		CLOTH_HAT.draw_back(canvas)
		ACTOR.draw_patch(canvas, PackedVector2Array(HEAD_WITH_CAP), Vector2.ZERO, Color.WHITE)
		CLOTH_HAT.draw_front(canvas)
	else:
		ACTOR.draw_patch(canvas, PackedVector2Array(HEAD_OUTLINE), Vector2.ZERO, Color.WHITE)
	if layers >= 2 and hat_style == HatStyle.HELMET:
		canvas.draw_set_transform_matrix(head_frame)
		_helmet(canvas)
	canvas.draw_set_transform_matrix(mirror)
	_arm(canvas, chest, pose[Joint.ELBOW], pose[Joint.HAND], LIGHT)
	var hand := pose[Joint.HAND]
	WEAPON.draw(canvas, &"wooden_sword", mirror * hand, weapon_angle, 0.80, facing)
	canvas.draw_set_transform_matrix(mirror)
	canvas.draw_rect(Rect2(hand - Vector2(2, 2), Vector2(4, 4)), INK)
	canvas.draw_rect(Rect2(hand - Vector2(1, 2), Vector2(3, 3)), LIGHT)
	if motion == &"slash" and phase >= 0.34 and phase < 0.56:
		var fade := 1.0 - smoothstep(0.39, 0.56, phase)
		var sweep := lerpf(-1.10, 0.55, inverse_lerp(0.34, 0.56, phase))
		canvas.draw_arc(Vector2(8, -21), 26, sweep - 0.72, sweep, 10, Color(Color("#e4c79b"), fade), 1.5)
	canvas.draw_set_transform(Vector2.ZERO)


static func _leg(canvas: CanvasItem, hip: Vector2, knee: Vector2, heel: Vector2, skin: Color, greaves: bool) -> void:
	_limb(canvas, hip, knee, skin, 6)
	_limb(canvas, knee, heel, skin, 4)
	canvas.draw_line(heel.lerp(knee, 0.63), heel, LINEN if not greaves else STEEL, 4.0)
	canvas.draw_line(heel.lerp(knee, 0.46), heel.lerp(knee, 0.28), LEATHER if not greaves else RIM, 4.0)
	canvas.draw_rect(Rect2(heel - Vector2(2, 2), Vector2(7, 3)), INK)
	canvas.draw_rect(Rect2(heel - Vector2(1, 2), Vector2(5, 2)), LEATHER if not greaves else STEEL)


static func _arm(canvas: CanvasItem, shoulder: Vector2, elbow: Vector2, hand: Vector2, skin: Color) -> void:
	var upper := shoulder + Vector2(0, 2)
	_limb(canvas, upper, elbow, skin, 5)
	_limb(canvas, elbow, hand, skin, 4)
	canvas.draw_line(elbow.lerp(hand, 0.37), elbow.lerp(hand, 0.75), LINEN, 4.0)


static func _limb(canvas: CanvasItem, start: Vector2, end: Vector2, color: Color, width: float) -> void:
	if start == end:
		return
	var along := (end - start).normalized()
	var outer := along.orthogonal() * width * 0.5
	_panel(canvas, [start - along - outer * 0.8, start - along + outer * 0.8,
		end + along + outer * 0.66, end + along - outer * 0.66], color)
	canvas.draw_line(start - outer * 0.37, end - outer * 0.30, color.lightened(0.17), 1.0)


static func _sash_tail(canvas: CanvasItem, sway: float, running: bool) -> void:
	var tip := Vector2(-13 if running else -10, (-2 if running else 4) + sway * 1.25)
	_panel(canvas, [Vector2(-2, -2), Vector2(-6, -2), tip + Vector2(-1, -2), tip,
		Vector2(-4, 2)], SASH)


static func _torso(canvas: CanvasItem, armored: bool) -> void:
	_panel(canvas, [Vector2(-5, -11), Vector2(3, -12), Vector2(6, -8), Vector2(4, 0),
		Vector2(-4, 2), Vector2(-7, -3)], SKIN)
	canvas.draw_line(Vector2(-4, -7), Vector2(3, -9), LIGHT, 1.0)
	canvas.draw_line(Vector2(-4, -2), Vector2(2, -4), SHADOW, 1.0)
	_panel(canvas, [Vector2(-6, -2), Vector2(5, -3), Vector2(4, 5), Vector2(-4, 6),
		Vector2(-7, 3)], LINEN)
	canvas.draw_line(Vector2(-4, 2), Vector2(-2, 5), Color("#737253"), 1.0)
	canvas.draw_line(Vector2(-6, -1), Vector2(5, -2), SASH, 2.0)
	if armored:
		_panel(canvas, [Vector2(-6, -10), Vector2(-2, -12), Vector2(4, -11), Vector2(7, -8),
			Vector2(5, -2), Vector2(-5, 0), Vector2(-7, -5)], Color("#36555d"))
		canvas.draw_line(Vector2(-5, -8), Vector2(5, -9), STEEL, 2.0)
		canvas.draw_line(Vector2(-5, -5), Vector2(5, -6), STEEL, 2.0)
		canvas.draw_line(Vector2(-5, -2), Vector2(4, -3), RIM, 1.0)


static func _helmet(canvas: CanvasItem) -> void:
	_panel(canvas, [Vector2(-10, -7), Vector2(-6, -14), Vector2(3, -16), Vector2(9, -13),
		Vector2(12, -7), Vector2(14, -5), Vector2(-11, -4)], Color("#4e676b"))
	canvas.draw_line(Vector2(-7, -11), Vector2(5, -13), STEEL, 2.0)
	canvas.draw_line(Vector2(-10, -6), Vector2(12, -7), RIM, 1.0)


static func _panel(canvas: CanvasItem, points: Array[Vector2], fill: Color) -> void:
	var polygon := PackedVector2Array(points)
	canvas.draw_colored_polygon(polygon, fill)
	polygon.append(polygon[0])
	canvas.draw_polyline(polygon, INK, 1.0)
