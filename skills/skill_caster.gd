class_name SkillCaster
extends Node
## Holds four skill slots, their cooldowns, unlock state and the mana pool.

signal mana_changed(mana: float, max_mana: float)
signal skill_cast(slot: int, skill: SkillData)
signal cast_failed(slot: int, reason: Result)
signal levels_changed

enum Result { OK, EMPTY, LOCKED, COOLDOWN, NO_MANA, MAX_LEVEL, NO_POINTS, LEVEL_TOO_LOW }

const SLOT_COUNT := 4

@export var max_mana := 50.0
@export var mana_regen := 4.0

var mana := 0.0
var slots: Array[SkillData] = []
var cooldowns := PackedFloat32Array()
## Skill id -> level. 0 means not learned yet.
var levels := {}
## Seconds since the last failed cast per slot, for HUD feedback.
var fail_flash := PackedFloat32Array()


func _init(skills: Array[SkillData] = []) -> void:
	slots.resize(SLOT_COUNT)
	cooldowns.resize(SLOT_COUNT)
	fail_flash.resize(SLOT_COUNT)
	for index in range(mini(skills.size(), SLOT_COUNT)):
		slots[index] = skills[index]
	reset(true)


## Refill mana and clear cooldowns. With `relock`, unlocks return to defaults.
func reset(relock := false) -> void:
	mana = max_mana
	cooldowns.fill(0.0)
	fail_flash.fill(0.0)
	if relock:
		levels.clear()
		for skill in slots:
			if skill != null:
				levels[skill.id] = 1 if skill.unlocked_by_default else 0
	mana_changed.emit(mana, max_mana)


func tick(delta: float) -> void:
	for index in range(SLOT_COUNT):
		cooldowns[index] = maxf(0.0, cooldowns[index] - delta)
		fail_flash[index] = maxf(0.0, fail_flash[index] - delta)
	if mana < max_mana:
		restore_mana(mana_regen * delta)


func check(slot: int) -> Result:
	var skill := get_skill(slot)
	if skill == null:
		return Result.EMPTY
	if not is_unlocked(skill.id):
		return Result.LOCKED
	if cooldowns[slot] > 0.0:
		return Result.COOLDOWN
	if mana < current(slot).mana_cost:
		return Result.NO_MANA
	return Result.OK


## Spends mana and starts the cooldown. Returns the skill, or null on failure.
func try_cast(slot: int) -> SkillData:
	var result := check(slot)
	if result != Result.OK:
		if slot >= 0 and slot < SLOT_COUNT:
			fail_flash[slot] = 0.25
		cast_failed.emit(slot, result)
		return null
	var skill := slots[slot]
	var data := current(slot)
	mana -= data.mana_cost
	cooldowns[slot] = data.cooldown
	mana_changed.emit(mana, max_mana)
	skill_cast.emit(slot, skill)
	return skill


func get_skill(slot: int) -> SkillData:
	return slots[slot] if slot >= 0 and slot < SLOT_COUNT else null


func slot_of(id: StringName) -> int:
	for index in range(SLOT_COUNT):
		if slots[index] != null and slots[index].id == id:
			return index
	return -1


## Level data in use for `slot` (level 1 numbers while still locked).
func current(slot: int) -> SkillLevel:
	var skill := get_skill(slot)
	return skill.at_level(maxi(level_of(skill.id), 1)) if skill != null else null


func level_of(id: StringName) -> int:
	return levels.get(id, 0)


func is_unlocked(id: StringName) -> bool:
	return level_of(id) > 0


func unlock(id: StringName) -> void:
	levels[id] = maxi(1, level_of(id))
	levels_changed.emit()


func can_upgrade(slot: int, progression: Progression) -> Result:
	var skill := get_skill(slot)
	if skill == null:
		return Result.EMPTY
	var level := level_of(skill.id)
	if level == 0:
		return Result.LOCKED
	if level >= skill.max_level():
		return Result.MAX_LEVEL
	var next := skill.at_level(level + 1)
	if progression.level < next.required_level:
		return Result.LEVEL_TOO_LOW
	if progression.skill_points < next.cost:
		return Result.NO_POINTS
	return Result.OK


func upgrade(slot: int, progression: Progression) -> Result:
	var result := can_upgrade(slot, progression)
	if result != Result.OK:
		return result
	var skill := get_skill(slot)
	var next_level := level_of(skill.id) + 1
	progression.spend(skill.at_level(next_level).cost)
	levels[skill.id] = next_level
	levels_changed.emit()
	return Result.OK


func restore_mana(amount: float) -> void:
	var before := mana
	mana = clampf(mana + amount, 0.0, max_mana)
	if mana != before:
		mana_changed.emit(mana, max_mana)


## 1.0 right after casting, 0.0 when ready.
func cooldown_ratio(slot: int) -> float:
	var data := current(slot)
	if data == null or data.cooldown <= 0.0:
		return 0.0
	return clampf(cooldowns[slot] / data.cooldown, 0.0, 1.0)


## Saved form: {"<skill id>": level}.
func to_save() -> Dictionary:
	var result := {}
	for id in levels:
		result[String(id)] = levels[id]
	return result


## Restores skill levels for skills in the slots. Unknown ids are ignored, levels clamped to the skill's range.
func load_save(data: Dictionary) -> void:
	for skill in slots:
		if skill != null and data.has(String(skill.id)):
			levels[skill.id] = clampi(int(data[String(skill.id)]), 0, skill.max_level())
	levels_changed.emit()
