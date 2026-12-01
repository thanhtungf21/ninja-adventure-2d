extends Node2D

const Actor := preload("res://art/actor_art.gd")
const Atlas := preload("res://art/ninja_atlas.gd")
const Run := preload("res://art/ninja_run.gd")
const Marker := preload("res://world/prototype/map_marker.gd")
const STARTING_WEAPON := preload("res://items/data/wooden_sword.tres")
const HEAD := Rect2(28, 142, 209, 118)
const INK := Color("#252638")

var runner: CharacterBody2D
var grip: Marker
var pose := &"idle"
var time := 0.0
var run_distance := 0.0
var climb_distance := 0.0
var reaction := 0.0
var last_position := Vector2.INF
var was_grounded := true
var particles: Array[Dictionary] = []


func reset() -> void:
	grip = null
	pose = &"idle"
	reaction = 0.0
	last_position = runner.position
	was_grounded = true
	particles.clear()
	queue_redraw()


func advance(delta: float, anchor: Marker) -> void:
	time += delta
	var travel := runner.position - last_position if last_position != Vector2.INF else Vector2.ZERO
	last_position = runner.position
	if travel.length_squared() > 90.0 * 90.0:
		travel = Vector2.ZERO
		particles.clear()
	var grounded := runner.is_on_floor()
	pose = &"idle"
	reaction = move_toward(reaction, 0.0, delta * 3.8)
	if anchor != null:
		pose = &"climb"
		var before := floori(climb_distance / 15.0)
		climb_distance += absf(travel.y)
		if anchor != grip or floori(climb_distance / 15.0) != before:
			reaction = 1.0
			_scatter(Vector2(anchor.global_position.x, global_position.y - 36), anchor.kind == Marker.Kind.TREE)
	elif runner.dash_time > 0.0:
		pose = &"dash"
	elif not grounded:
		pose = &"jump" if runner.velocity.y < 0.0 else &"fall"
	elif absf(travel.x) > 0.4:
		pose = &"run"
		var step := floori(run_distance / (Run.RUN_CYCLE_DISTANCE * 0.5))
		run_distance += absf(travel.x)
		if floori(run_distance / (Run.RUN_CYCLE_DISTANCE * 0.5)) != step:
			_scatter(global_position, false)
	if grounded and not was_grounded and travel.y >= 0 and grip == null:
		_scatter(global_position, false)
	grip = anchor
	was_grounded = grounded
	for index in range(particles.size() - 1, -1, -1):
		var particle := particles[index]
		particle.age += delta
		if particle.age >= 0.40:
			particles.remove_at(index)
	queue_redraw()


func _scatter(at: Vector2, leaves: bool) -> void:
	for index in range(5):
		var velocity := Vector2((index - 2) * 21.0, -19.0 - (index % 3) * 18.0)
		particles.append({"at": at, "velocity": velocity, "age": 0.0, "leaves": leaves})


func _draw() -> void:
	for particle in particles:
		var age: float = particle.age
		var point: Vector2 = to_local(particle.at + particle.velocity * age + Vector2(0, 94 * age * age))
		var tint := Color("#d0d278" if particle.leaves else "#c7aa7e")
		tint.a = (1.0 - age / 0.40) * 0.92
		var size := Vector2(7, 3) if particle.leaves else Vector2(4, 3)
		draw_rect(Rect2(point.round(), size), tint)
	if grip != null and is_instance_valid(grip):
		_draw_climb(to_local(grip.global_position).x)
		return
	if pose == &"dash":
		draw_line(Vector2(-runner.facing * 58, -23), Vector2(-runner.facing * 18, -23), Color("#a3ecd0"), 3)
	var breath := (1.0 - cos(time / 2.5 * TAU)) * 0.5
	Actor.ninja(self, STARTING_WEAPON, runner.facing, pose, 0.0, runner.equipment,
		false, 2.0, Vector2.ZERO, 0.0, breath, run_distance / Run.RUN_CYCLE_DISTANCE, pose == &"run")


func _draw_climb(anchor_x: float) -> void:
	var phase := cos(climb_distance / 30.0 * TAU)
	var hold := Vector2(anchor_x, 0)
	var body := hold + Vector2(-24 - reaction * 1.6, -28)
	var high := hold + Vector2(-4, -50 - roundf(phase * 8.0))
	var low := hold + Vector2(-7, -38 + roundf(phase * 7.0))
	var rear_foot := hold + Vector2(-2, -4 + phase * 7)
	var front_foot := hold + Vector2(-5, -2 - phase * 6)
	_limb(body + Vector2(1, 1), hold + Vector2(-13, -15), rear_foot, Color("#49515f"), 8)
	_limb(body + Vector2(4, 4), hold + Vector2(-21, -8), front_foot, Color("#666879"), 9)
	draw_rect(Rect2(rear_foot + Vector2(-5, -4), Vector2(8, 4)), Color("#9c907f"))
	draw_rect(Rect2(front_foot + Vector2(-5, -4), Vector2(9, 4)), Color("#d9c29b"))
	draw_rect(Rect2(front_foot + Vector2(-5, 0), Vector2(10, 3)), INK)
	_limb(body + Vector2(3, -11), hold + Vector2(-13, -35), low, Color("#a58f79"), 7)
	var shoulders := body + Vector2(-9, -18)
	draw_rect(Rect2(shoulders, Vector2(22, 24)), INK)
	draw_rect(Rect2(shoulders + Vector2(2, 2), Vector2(18, 18)), Color("#344a73"))
	draw_rect(Rect2(shoulders + Vector2(3, 18), Vector2(16, 3)), Color("#c0a080"))
	draw_texture_rect_region(Atlas.ATLAS, Rect2(body + Vector2(-35, -42 - absf(phase) * 2.0), HEAD.size * 0.27), HEAD)
	_limb(body + Vector2(4, -12), hold + Vector2(-11, -40), high, Color("#e1c6a1"), 8)
	draw_rect(Rect2(high + Vector2(-3, -3), Vector2(6, 6)), Color("#edc498"))
	draw_rect(Rect2(low + Vector2(-2, -2), Vector2(5, 5)), Color("#b59982"))


func _limb(from: Vector2, joint: Vector2, to: Vector2, tint: Color, width: float) -> void:
	var line := PackedVector2Array([from.round(), joint.round(), to.round()])
	draw_polyline(line, INK, width + 3.0)
	draw_polyline(line, tint, width)
