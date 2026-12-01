class_name Beetle
extends Enemy
## Bark Beetle: telegraphs, then charges with super armor.


func _draw() -> void:
	var warning := phase == Phase.WINDUP
	var shell := Color("#d18086") if warning else Color("#a87586")
	if phase == Phase.STUNNED or phase == Phase.HITSTUN:
		shell = Color("#8a7fa0")
	if flash > 0.0:
		shell = Color.WHITE
	var moving := absf(velocity.x) > 5.0
	for leg in range(3):
		var x := (leg - 1) * 13.0
		var stride := sin(elapsed * 17.0 + leg) * 4.0 if moving else 0.0
		draw_line(Vector2(x, -11), Vector2(x + stride, -1), INK, 5)
	draw_circle(Vector2(-4, -17), 19, INK)
	draw_circle(Vector2(-4, -19), 15, shell)
	draw_line(Vector2(-16, -22), Vector2(7, -22), Color("#f2b392"), 2)
	draw_circle(Vector2(direction * 16, -12), 10, INK)
	draw_circle(Vector2(direction * 19, -15), 2.8, GOLD)
	draw_health_bar(-46)
	draw_status(-54)
