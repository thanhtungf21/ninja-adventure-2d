class_name Health
extends Node
## Hit points for anything that can be damaged.

signal changed(current: int, maximum: int)
signal died

@export var max_health := 3

var current := 0


func _init(maximum := 3) -> void:
	max_health = maximum
	current = maximum


func damage(amount: int) -> int:
	if current <= 0 or amount <= 0:
		return 0
	var dealt := mini(amount, current)
	current -= dealt
	changed.emit(current, max_health)
	if current == 0:
		died.emit()
	return dealt


func heal(amount: int) -> int:
	if current <= 0 or amount <= 0:
		return 0
	var restored := mini(amount, max_health - current)
	current += restored
	if restored > 0:
		changed.emit(current, max_health)
	return restored


## Changes the maximum. Gaining max health adds the difference; losing it only clamps.
func set_max(value: int) -> void:
	value = maxi(1, value)
	if current > 0 and value > max_health:
		current += value - max_health
	max_health = value
	current = mini(current, max_health)
	changed.emit(current, max_health)


func refill() -> void:
	current = max_health
	changed.emit(current, max_health)


func is_dead() -> bool:
	return current <= 0
