class_name ItemDB
extends RefCounted
## Looks items up by id, for loading saves. Add every new item here.

const ITEMS: Array[ItemData] = [
	preload("res://items/data/wooden_sword.tres"),
	preload("res://items/data/bamboo_sword.tres"),
	preload("res://items/data/bamboo_staff.tres"),
	preload("res://items/data/ironwood_staff.tres"),
	preload("res://items/data/gold_bamboo_sword.tres"),
	preload("res://items/data/thunder_staff.tres"),
	preload("res://items/data/stream_sabers.tres"),
	preload("res://items/data/bamboo_spear.tres"),
	preload("res://items/data/grass_sickle.tres"),
	preload("res://items/data/wood_glaive.tres"),
	preload("res://items/data/steel_sabers.tres"),
	preload("res://items/data/iron_spear.tres"),
	preload("res://items/data/steel_sickle.tres"),
	preload("res://items/data/steel_glaive.tres"),
	preload("res://items/data/cloth_hat.tres"),
	preload("res://items/data/head_wrap.tres"),
	preload("res://items/data/palm_hat.tres"),
	preload("res://items/data/guard_helmet.tres"),
	preload("res://items/data/cloth_armor.tres"),
	preload("res://items/data/grass_boots.tres"),
	preload("res://items/data/bark_shard.tres"),
	preload("res://items/data/small_potion.tres"),
]


## Returns the item with this id, or null (with a warning) when it no longer exists.
static func find(id: String) -> ItemData:
	for item in ITEMS:
		if String(item.id) == id:
			return item
	push_warning("Save: unknown item id '%s' skipped" % id)
	return null
