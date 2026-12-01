extends RefCounted
## Visual proposal for a moving, grounded attack.

const DUST := Color("#c3ad7e")
const EDGE := Color("#fff1d0")


static func draw_foot_trail(canvas: CanvasItem, direction: float, progress: float) -> void:
	var fade := smoothstep(0.0, 0.18, progress) * (1.0 - smoothstep(0.51, 1.0, progress))
	for index in range(5):
		var offset := float(index)
		var start := Vector2(-direction * (15.0 + offset * 6.0 + 14.0 * progress), -3.0 - offset * 1.6)
		var length := 11.0 - offset * 1.2
		canvas.draw_line(start, start - Vector2(direction * length, -1.0),
			Color(DUST, fade * (0.77 - offset * 0.12)), 2.0 if index < 2 else 1.0)
		if index < 4:
			var mote := (start - Vector2(direction * (8.0 + offset), 5.0 + progress * 9.0)).round()
			canvas.draw_rect(Rect2(mote, Vector2(2.0, 2.0)), Color(DUST.lightened(0.18), fade * 0.62))


static func draw_blade_accent(canvas: CanvasItem, direction: float, sweep: ComboStep, progress: float) -> void:
	var fade := smoothstep(0.0, 0.20, progress) * (1.0 - smoothstep(0.62, 1.0, progress))
	var center := Vector2(sweep.sweep_offset.x, -29.0 - sweep.lift + sweep.sweep_offset.y)
	var mirrored := -1.0 if sweep.sweep_reverse else 1.0
	var angle := deg_to_rad(sweep.sweep_angle)
	var tip_angle := lerpf(-1.02, 0.44, progress)
	var radius := sweep.sweep_radius + 3.0
	for index in range(2):
		var end_angle := tip_angle - float(index) * 0.34
		var points := PackedVector2Array()
		for segment in range(6):
			var arc_angle := end_angle - (5.0 - float(segment)) * 0.05
			var point := Vector2.from_angle(arc_angle) * (radius + float(index) * 3.0)
			point.x *= mirrored
			point = center + point.rotated(angle)
			point.x *= direction
			points.append(point.round())
		canvas.draw_polyline(points, Color(EDGE, fade * (0.89 - float(index) * 0.43)), 1.5)
