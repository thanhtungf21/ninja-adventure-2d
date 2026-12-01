extends RefCounted
## Slash trails drawn in front of the attacker. Shapes face right; flip with the canvas transform.

static func draw(canvas: CanvasItem, shape: int, radius: float, fill: Color, edge: Color) -> void:
	match shape:
		ComboStep.SweepShape.LONG_ARC:
			crescent(canvas, radius, -1.45, 0.62, 5.0, fill, edge)
		ComboStep.SweepShape.CHOP:
			crescent(canvas, radius, -1.95, 0.95, 12.0, fill, edge)
		ComboStep.SweepShape.STAB:
			stab(canvas, radius, fill, edge)
		ComboStep.SweepShape.CROSS:
			var offset := Vector2(0, radius * 0.45)
			crescent(canvas, radius, -1.47, 0.08, 8.5, fill, edge, offset)
			crescent(canvas, radius, -0.77, 0.78, 8.5, fill, edge, -offset)
		_:
			crescent(canvas, radius, -1.12, 0.43, 8.5, fill, edge)


## Crescent between two angles; thickest in the middle of the swing.
static func crescent(canvas: CanvasItem, radius: float, from: float, to: float, thickness: float, fill: Color, edge: Color, offset := Vector2.ZERO) -> void:
	const STEPS := 20
	var points := PackedVector2Array()
	for step in range(STEPS + 1):
		var angle := lerpf(from, to, float(step) / STEPS)
		points.append((offset + Vector2.from_angle(angle) * radius).round())
	for step in range(STEPS, -1, -1):
		var progress := float(step) / STEPS
		var angle := lerpf(from, to, progress)
		var width := 1.5 + sin(progress * PI) * thickness
		points.append((offset + Vector2.from_angle(angle) * (radius - width)).round())
	canvas.draw_colored_polygon(points, fill)
	var span := to - from
	canvas.draw_arc(offset + Vector2(-2, 2), radius - thickness - 2.5, from - span * 0.01, from + span * 0.425, 8, edge, 1.5)


## Straight thrust line, widest near the hand.
static func stab(canvas: CanvasItem, length: float, fill: Color, edge: Color) -> void:
	var points := PackedVector2Array([Vector2(4, -4), Vector2(length, 0), Vector2(4, 4), Vector2(10, 0)])
	canvas.draw_colored_polygon(points, fill)
	canvas.draw_line(Vector2(10, -1), Vector2(length * 0.8, -1), edge, 1.5)
