class_name Beetle
extends Enemy
## Bark Beetle: telegraphs, then charges with super armor.

const ActorArt := preload("res://art/actor_art.gd")


func _draw() -> void:
	var motion := elapsed * 17.0 if absf(velocity.x) > 5.0 else 0.0
	ActorArt.beetle(self, direction, phase, motion, flash, status_tint())
	draw_health_bar(-39)
	draw_status(-48)
