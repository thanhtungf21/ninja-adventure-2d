class_name Inventory
extends Node
## Bag with a fixed number of slots. Each slot is null or {"item": ItemData, "count": int}.

signal changed

const SIZE := 24

var slots: Array = []


func _init() -> void:
	slots.resize(SIZE)


## Adds up to `count` items and returns how many did not fit.
func add(item: ItemData, count := 1) -> int:
	var left := count
	if item.stack_max > 1:
		for entry in slots:
			if left == 0:
				break
			if entry != null and entry.item.id == item.id and entry.count < item.stack_max:
				var moved := mini(left, item.stack_max - entry.count)
				entry.count += moved
				left -= moved
	for index in range(SIZE):
		if left == 0:
			break
		if slots[index] == null:
			var moved := mini(left, item.stack_max)
			slots[index] = {"item": item, "count": moved}
			left -= moved
	if left != count:
		changed.emit()
	return left


## Removes `count` items of this kind. Fails without changes if there are not enough.
func remove(item: ItemData, count := 1) -> bool:
	if count_of(item) < count:
		return false
	var left := count
	for index in range(SIZE - 1, -1, -1):
		var entry = slots[index]
		if entry == null or entry.item.id != item.id:
			continue
		var taken := mini(left, entry.count)
		entry.count -= taken
		left -= taken
		if entry.count == 0:
			slots[index] = null
		if left == 0:
			break
	changed.emit()
	return true


func remove_at(index: int, count := 1) -> void:
	var entry = slots[index]
	if entry == null:
		return
	entry.count -= count
	if entry.count <= 0:
		slots[index] = null
	changed.emit()


func item_at(index: int) -> ItemData:
	var entry = slots[index] if index >= 0 and index < SIZE else null
	return entry.item if entry != null else null


func count_at(index: int) -> int:
	var entry = slots[index] if index >= 0 and index < SIZE else null
	return entry.count if entry != null else 0


func set_at(index: int, item: ItemData, count := 1) -> void:
	slots[index] = {"item": item, "count": count} if item != null else null
	changed.emit()


func count_of(item: ItemData) -> int:
	var total := 0
	for entry in slots:
		if entry != null and entry.item.id == item.id:
			total += entry.count
	return total


func used_slots() -> int:
	var used := 0
	for entry in slots:
		if entry != null:
			used += 1
	return used
