class_name Shuriken
extends Hitbox
## Thrown star: flies straight, vanishes on the first hit, on terrain or after its lifetime.

var velocity := Vector2.ZERO
var lifetime := 0.8
var spin := 0.0


## Targets it can still hit before vanishing.
var hits_left := 1


func _init(target_layer: int, speed: float, direction: float, power: int, angle := 0.0, pierce := 0) -> void:
	super(target_layer | Layers.WORLD, Vector2(14, 14))
	velocity = Vector2(speed * direction, 0.0).rotated(angle * direction)
	damage = power
	knockback = Vector2(110, -60)
	hits_left = pierce + 1
	active = true
	hit_landed.connect(_on_hit_landed)
	body_entered.connect(func(_body: Node2D) -> void: queue_free())


func _on_hit_landed(_hurtbox: Hurtbox) -> void:
	hits_left -= 1
	if hits_left <= 0:
		active = false
		queue_free()


func _physics_process(delta: float) -> void:
	position += velocity * delta
	spin += delta * 24.0
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	super(delta)
	queue_redraw()


func _draw() -> void:
	for index in range(4):
		var angle := spin + index * PI / 2.0
		var tip := Vector2.from_angle(angle) * 8.0
		var side := Vector2.from_angle(angle + PI / 4.0) * 3.0
		draw_colored_polygon(PackedVector2Array([tip, side, Vector2.ZERO]), Color("#dfe8ef"))
	draw_circle(Vector2.ZERO, 2.5, Color("#162136"))
