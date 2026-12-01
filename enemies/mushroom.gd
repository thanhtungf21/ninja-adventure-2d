class_name Mushroom
extends Enemy
## Stubby Mushroom: the easiest enemy. Slow, long telegraph, any hit interrupts it.

const ActorArt := preload("res://art/actor_art.gd")


func _draw() -> void:
	var motion := elapsed * 17.0 if absf(velocity.x) > 5.0 else 0.0
	ActorArt.mushroom(self, direction, phase, motion, flash, status_tint())
	draw_health_bar(-39)
	draw_status(-48)
