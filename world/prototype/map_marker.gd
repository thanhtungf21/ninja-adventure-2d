@tool
extends Node2D

enum Kind { CHECKPOINT, STATION, EXIT, LADDER, TREE, TRAP, TRAINER, LAMP, CACHE }

const ForestArt := preload("res://art/forest_art.gd")
const TerrainKit := preload("res://art/terrain_kit.gd")
const EnvironmentProps := preload("res://art/concepts/environments/bo-mau-dao-cu.png")
const TREE_REGION := Rect2(1352, 26, 404, 440)

@export var kind: Kind:
	set(value):
		kind = value
		queue_redraw()
@export var height := 100.0:
	set(value):
		height = value
		queue_redraw()
@export var target: StringName
@export var caption := ""
@export var stop_at_top := false
## Progress flag that must be set before the marker appears and can be used.
@export var requires: StringName
var active := false
var firing := false


func interaction_bounds() -> Rect2:
	if kind == Kind.LADDER or kind == Kind.TREE:
		return Rect2(position - Vector2(19, height + 12), Vector2(38, height + 24))
	return Rect2(position - Vector2(32, 34), Vector2(64, 50))


func _draw() -> void:
	match kind:
		Kind.CHECKPOINT:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.73, 0.73))
			ForestArt.checkpoint(self, Vector2.ZERO, active, 0.0)
			draw_set_transform(Vector2.ZERO)
		Kind.STATION:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.38, 0.38))
			ForestArt.gate(self, Vector2.ZERO, active)
			draw_set_transform(Vector2.ZERO)
		Kind.EXIT:
			draw_rect(Rect2(-24, -62, 48, 62), Color("#172229"))
			draw_polyline(PackedVector2Array([Vector2(-26, 0), Vector2(-26, -48),
				Vector2(-15, -62), Vector2(15, -62), Vector2(26, -48), Vector2(26, 0)]),
				Color("#ad9271"), 5)
			draw_line(Vector2(-10, -27), Vector2(12, -27), Color("#e8cc94"), 3)
			draw_line(Vector2(4, -34), Vector2(12, -27), Color("#e8cc94"), 3)
			draw_line(Vector2(4, -20), Vector2(12, -27), Color("#e8cc94"), 3)
		Kind.LADDER, Kind.TREE:
			_draw_climb()
		Kind.TRAP:
			draw_rect(Rect2(-9, -33, 18, 22), Color("#35494d"))
			draw_rect(Rect2(-7, -27, 14, 7), Color("#1a2225"))
			draw_circle(Vector2(0, -24), 3, Color("#ff815d") if active else Color("#667574"))
			if firing:
				draw_line(Vector2(0, -24), Vector2(height, -24), Color("#ffb080"), 3)
		Kind.TRAINER:
			draw_rect(Rect2(-21, -37, 42, 33), Color("#473854"))
			draw_rect(Rect2(-18, -34, 36, 27), Color("#9c7cba"), false, 2)
			draw_polyline(PackedVector2Array([Vector2(-9, -14), Vector2(0, -25),
				Vector2(9, -14)]), Color("#f0d8fb"), 3)
		Kind.LAMP:
			var light := Color("#ffd48b") if active else Color("#8e93a2")
			if active:
				draw_circle(Vector2(0, -33), 31, Color(1, 0.74, 0.38, 0.15))
			draw_line(Vector2(0, 0), Vector2(0, -48), Color("#573e39"), 5)
			draw_rect(Rect2(-9, -43, 18, 20), light)
			draw_rect(Rect2(-9, -43, 18, 20), Color("#604737"), false, 2)
		Kind.CACHE:
			draw_rect(Rect2(-14, -16, 28, 16), Color("#aa8354") if not active else Color("#65524a"))
			draw_rect(Rect2(-14, -16, 28, 16), Color("#4e372c"), false, 2)
			draw_rect(Rect2(-3, -11, 6, 5), Color("#efd193") if not active else Color("#857360"))


## Ladders keep a fixed rung spacing at any height; a ladder that needs a flag is the dropped rope shortcut.
func _draw_climb() -> void:
	if kind == Kind.TREE:
		var tree_height := height + 45.0
		draw_texture_rect_region(EnvironmentProps, Rect2(-46, -tree_height,
			tree_height * TREE_REGION.size.x / TREE_REGION.size.y, tree_height), TREE_REGION)
		TerrainKit.ladder(self, Vector2(0, -4), height - 8.0)
	elif not requires.is_empty():
		TerrainKit.rope_ladder(self, Vector2.ZERO, height, 1.0)
	else:
		TerrainKit.ladder(self, Vector2.ZERO, height)
