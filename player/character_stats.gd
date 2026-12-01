class_name CharacterStats
extends Node
## Derived stats: base values plus everything worn.

signal changed

const BASE_ATTACK := 5
const BASE_HEALTH := 100
const BASE_ARMOR := 0
const BASE_SPEED := 245.0
## Boots can add at most this much speed. Level gaps are measured against it.
const SPEED_CAP := 0.15

var attack := BASE_ATTACK
var max_health := BASE_HEALTH
var armor := BASE_ARMOR
var speed_bonus := 0.0
var move_speed := BASE_SPEED


func recalc(equipment: Equipment) -> void:
	var result := compute(equipment.worn())
	attack = result.attack
	max_health = result.max_health
	armor = result.armor
	speed_bonus = result.speed_bonus
	move_speed = result.move_speed
	changed.emit()


## Stats if `item` were worn in its slot instead of the current one.
func preview(equipment: Equipment, item: ItemData) -> Dictionary:
	var worn: Array[ItemData] = []
	for slot in Equipment.SLOTS:
		var current := equipment.get_item(slot)
		if slot == item.slot:
			worn.append(item)
		elif current != null:
			worn.append(current)
	return compute(worn)


func snapshot() -> Dictionary:
	return {"attack": attack, "max_health": max_health, "armor": armor, "speed_bonus": speed_bonus, "move_speed": move_speed}


static func compute(worn: Array[ItemData]) -> Dictionary:
	var total_attack := BASE_ATTACK
	var total_health := BASE_HEALTH
	var total_armor := BASE_ARMOR
	var pct := 0.0
	for item in worn:
		total_attack += item.attack
		total_health += item.health
		total_armor += item.armor
		pct += item.speed_pct
	var bonus := clampf(pct, -0.5, SPEED_CAP)
	return {
		"attack": total_attack,
		"max_health": total_health,
		"armor": total_armor,
		"speed_bonus": bonus,
		"move_speed": BASE_SPEED * (1.0 + bonus),
	}


## Damage after armor. Percentage reduction: 100 armor halves damage, never below 1.
static func mitigate(raw: int, armor_value: int) -> int:
	if raw <= 0:
		return 0
	return maxi(1, roundi(raw * 100.0 / (100.0 + maxf(armor_value, 0.0))))
