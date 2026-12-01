class_name ItemData
extends Resource
## One kind of item. Create a .tres from this script to add an item.

enum Kind { EQUIPMENT, MATERIAL, CONSUMABLE, QUEST }
enum Slot { NONE, WEAPON, HAT, ARMOR, BOOTS }
enum Rarity { COMMON, GOOD, RARE, LEGENDARY }

const RARITY_NAMES := ["Thường", "Tốt", "Hiếm", "Truyền thuyết"]

const SLOT_NAMES := {
	Slot.NONE: "",
	Slot.WEAPON: "Vũ khí",
	Slot.HAT: "Nón",
	Slot.ARMOR: "Áo",
	Slot.BOOTS: "Giày",
}
const KIND_NAMES := {
	Kind.EQUIPMENT: "Trang bị",
	Kind.MATERIAL: "Nguyên liệu",
	Kind.CONSUMABLE: "Tiêu hao",
	Kind.QUEST: "Vật phẩm nhiệm vụ",
}

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
@export var kind := Kind.MATERIAL
@export var slot := Slot.NONE
@export var rarity := Rarity.COMMON
@export var attack := 0
@export var health := 0
@export var armor := 0
## Fraction, 0.08 = +8% move speed.
@export var speed_pct := 0.0
## Hit points restored when used (CONSUMABLE).
@export var heal := 0
@export var stack_max := 1
@export var color := Color.WHITE
## Swing timing and reach (WEAPON slot only). Empty means the unarmed profile.
@export var weapon: WeaponProfile
## Transparent keeps the profile's default trail palette.
@export var trail_color := Color.TRANSPARENT
@export var effects: Array[WeaponEffect] = []
@export var effect_description := ""


func is_equipment() -> bool:
	return kind == Kind.EQUIPMENT and slot != Slot.NONE


func type_label() -> String:
	if is_equipment():
		return "%s · %s" % [KIND_NAMES[kind], SLOT_NAMES[slot]]
	return KIND_NAMES[kind]
