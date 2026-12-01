class_name Hitbox
extends Area2D
## Damage area. While active it strikes each overlapping Hurtbox once.

signal hit_landed(hurtbox: Hurtbox)

var damage := 1
## Captured by the attacker when a basic swing starts.
var weapon_effects: Array[WeaponEffect] = []
var finisher := false
var breaks_armor := false
var pull := false
## x is pushed away from the hitbox, y is applied as is (negative = up).
var knockback := Vector2(160, -120)
var source: Node
var shape: RectangleShape2D
var collider: CollisionShape2D
var active := false: set = set_active

var _struck := {}


func _init(target_layer: int, size := Vector2(40, 40)) -> void:
	collision_layer = 0
	collision_mask = target_layer
	monitoring = true
	monitorable = false
	shape = RectangleShape2D.new()
	shape.size = size
	collider = CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)


func set_box(size: Vector2, offset: Vector2) -> void:
	shape.size = size
	collider.position = offset


func set_active(value: bool) -> void:
	if value and not active:
		_struck.clear()
	active = value


## Horizontal sign pointing from this hitbox toward `target`.
func push_direction(target: Node2D, fallback: float) -> float:
	var dx := target.global_position.x - (global_position.x + collider.position.x)
	return signf(dx) if absf(dx) > 2.0 else fallback


func _physics_process(_delta: float) -> void:
	if active:
		strike_overlaps()


func strike_overlaps() -> void:
	for area in get_overlapping_areas():
		if not active:
			return
		var hurtbox := area as Hurtbox
		if hurtbox == null or not hurtbox.monitorable:
			continue
		var id := hurtbox.get_instance_id()
		if _struck.has(id):
			continue
		_struck[id] = true
		hurtbox.receive(self)
		hit_landed.emit(hurtbox)
