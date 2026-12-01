class_name Mushroom
extends Enemy
## Stubby Mushroom: the easiest enemy. Slow, long telegraph, any hit interrupts it.

const CAP := Color("#c96f5a")
const CAP_ANGRY := Color("#ef5a4c")
const STEM := Color("#efe0c4")
const SPOT := Color("#f7ead2")


func _draw() -> void:
	var swell := 1.0 + windup_progress() * 0.3
	var lean := 0.0
	if phase == Phase.ATTACK:
		lean = direction * 6.0
	var cap_color := CAP.lerp(CAP_ANGRY, windup_progress())
	if flash > 0.0:
		cap_color = Color.WHITE

	draw_rect(Rect2(-8 + lean * 0.4, -14, 16, 14), INK)
	draw_rect(Rect2(-6 + lean * 0.4, -13, 12, 12), STEM)
	var bob := sin(elapsed * 4.0) * 1.0 if phase == Phase.PATROL or phase == Phase.CHASE else 0.0
	var center := Vector2(lean, -14 + bob)
	var radius := 17.0 * swell
	var points := PackedVector2Array()
	for index in range(17):
		var angle := PI + PI * float(index) / 16.0
		points.append(center + Vector2(cos(angle) * radius, sin(angle) * radius * 0.8))
	draw_colored_polygon(points, INK)
	var inner := PackedVector2Array()
	for point in points:
		inner.append(center + (point - center) * 0.86)
	draw_colored_polygon(inner, cap_color)
	draw_circle(center + Vector2(-6, -7) * swell, 3.0 * swell, SPOT)
	draw_circle(center + Vector2(5, -10) * swell, 2.2 * swell, SPOT)

	var eye := Vector2(direction * 3.0 + lean * 0.4, -8)
	if phase == Phase.HITSTUN or phase == Phase.STUNNED:
		draw_line(eye + Vector2(-2, -2), eye + Vector2(2, 2), INK, 1.5)
		draw_line(eye + Vector2(-2, 2), eye + Vector2(2, -2), INK, 1.5)
	else:
		draw_circle(eye, 1.8, INK)
	draw_health_bar(-40.0 * swell)
	draw_status(-48.0 * swell)
