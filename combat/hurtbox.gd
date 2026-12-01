class_name Hurtbox
extends Area2D
## Area that can be struck by a Hitbox. The owner decides what a hit does.

signal hit_received(hitbox: Hitbox)

var shape: RectangleShape2D
var collider: CollisionShape2D


func _init(layer: int, size: Vector2, offset: Vector2) -> void:
	collision_layer = layer
	collision_mask = 0
	monitoring = false
	monitorable = true
	shape = RectangleShape2D.new()
	shape.size = size
	collider = CollisionShape2D.new()
	collider.shape = shape
	collider.position = offset
	add_child(collider)


func set_box(size: Vector2, offset: Vector2) -> void:
	shape.size = size
	collider.position = offset


func set_enabled(enabled: bool) -> void:
	set_deferred("monitorable", enabled)


func receive(hitbox: Hitbox) -> void:
	hit_received.emit(hitbox)
