extends "res://world/prototype/map_atlas.gd"

const START := Vector2(1120, 429)


func _ready() -> void:
	checkpoint_room = &"forest_steps"
	checkpoint_marker = &""
	super._ready()
	_place(START)


func _load() -> void:
	pass


func _save() -> void:
	pass
