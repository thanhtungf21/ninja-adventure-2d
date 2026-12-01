class_name Equipment
extends Node
## The four worn items: weapon, hat, armor, boots.

signal changed

const SLOTS: Array[int] = [ItemData.Slot.WEAPON, ItemData.Slot.HAT, ItemData.Slot.ARMOR, ItemData.Slot.BOOTS]

var items := {}


func get_item(slot: int) -> ItemData:
	return items.get(slot)


func worn() -> Array[ItemData]:
	var result: Array[ItemData] = []
	for slot in SLOTS:
		if items.has(slot):
			result.append(items[slot])
	return result


func set_item(slot: int, item: ItemData) -> void:
	if item == null:
		items.erase(slot)
	else:
		items[slot] = item
	changed.emit()


## Wears the bag item at `index`; whatever was worn takes its place in the bag.
func equip_from(bag: Inventory, index: int) -> bool:
	var item := bag.item_at(index)
	if item == null or not item.is_equipment():
		return false
	var previous := get_item(item.slot)
	bag.set_at(index, previous, 1)
	set_item(item.slot, item)
	return true


## Moves the worn item back to the bag. Fails when the bag is full.
func unequip(slot: int, bag: Inventory) -> bool:
	var item := get_item(slot)
	if item == null or bag.add(item) > 0:
		return false
	set_item(slot, null)
	return true


## Saved form: {"<slot number>": "<item id>"}.
func to_save() -> Dictionary:
	var result := {}
	for slot in items:
		result[str(slot)] = String(items[slot].id)
	return result


## Restores worn items. Slots missing from the save end up empty; items in the wrong slot are skipped.
func load_save(data: Dictionary) -> void:
	items.clear()
	for slot in SLOTS:
		var id = data.get(str(slot))
		if id == null:
			continue
		var item := ItemDB.find(str(id))
		if item != null and item.is_equipment() and item.slot == slot:
			items[slot] = item
	changed.emit()
