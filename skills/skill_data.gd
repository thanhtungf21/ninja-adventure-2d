class_name SkillData
extends Resource
## One castable skill. Create a .tres from this script to add a skill.

enum Kind { DASH, SLASH, PROJECTILE, HEAL }

@export var id: StringName
@export var display_name := ""
## Two letters shown inside the HUD slot.
@export var short_name := ""
@export_multiline var description := ""
@export var kind := Kind.SLASH
## How long the cast locks the character (dash length for DASH).
@export var duration := 0.2
@export var hitbox_size := Vector2(60, 40)
## Hitbox centre relative to the feet; x is mirrored by facing.
@export var hitbox_offset := Vector2(30, -20)
@export var color := Color.WHITE
@export var unlocked_by_default := true
## levels[0] is level 1.
@export var levels: Array[SkillLevel] = []


func max_level() -> int:
	return levels.size()


## Data for `level` (1-based), clamped to the valid range.
func at_level(level: int) -> SkillLevel:
	if levels.is_empty():
		return null
	return levels[clampi(level, 1, levels.size()) - 1]


## Short Vietnamese summary of one level, for the skill screen.
func summary(level: int) -> String:
	var data := at_level(level)
	if data == null:
		return ""
	var parts: Array[String] = []
	match kind:
		Kind.DASH:
			parts.append("Lướt %dpx" % roundi(data.power * duration))
		Kind.SLASH:
			parts.append("Sát thương ×%.2f" % data.multiplier)
			if data.area_scale > 1.0:
				parts.append("vùng +%d%%" % roundi((data.area_scale - 1.0) * 100.0))
		Kind.PROJECTILE:
			parts.append("Sát thương ×%.2f" % data.multiplier)
			parts.append("%d phi tiêu" % data.count)
			if data.pierce > 0:
				parts.append("xuyên %d" % data.pierce)
		Kind.HEAL:
			parts.append("Hồi %d%% máu" % roundi(data.power * 100.0))
	parts.append("%d mana" % roundi(data.mana_cost))
	parts.append("hồi %.1fs" % data.cooldown)
	return " · ".join(parts)
