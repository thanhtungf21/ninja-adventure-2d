class_name Progression
extends Node
## Experience, character level and unspent skill points.

signal changed
signal leveled_up(level: int)

const STARTING_POINTS := 1

var level := 1
var xp := 0
var skill_points := STARTING_POINTS


func xp_to_next() -> int:
	return 30 * level


func add_xp(amount: int) -> void:
	if amount <= 0:
		return
	xp += amount
	while xp >= xp_to_next():
		xp -= xp_to_next()
		level += 1
		skill_points += 1
		leveled_up.emit(level)
	changed.emit()


func spend(points: int) -> bool:
	if points > skill_points:
		return false
	skill_points -= points
	changed.emit()
	return true


func to_save() -> Dictionary:
	return {"level": level, "xp": xp, "skill_points": skill_points}


func load_save(data: Dictionary) -> void:
	level = maxi(1, int(data.get("level", 1)))
	xp = clampi(int(data.get("xp", 0)), 0, xp_to_next() - 1)
	skill_points = maxi(0, int(data.get("skill_points", STARTING_POINTS)))
	changed.emit()
