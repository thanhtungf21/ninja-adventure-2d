extends Node2D

const GATE := preload("res://world/prototype/maps/forest/forest_gate.tscn")
const MUSHROOM := preload("res://enemies/data/mushroom.tres")
const FOREST_ART := preload("res://art/forest_art.gd")
const HUD := preload("res://demo/hud.gd")
const MENU := preload("res://demo/game_menu.gd")
const START := Vector2(145, 430)
const VIEW := Vector2(960, 540)
const OPENING_ZOOM := 1.30

var area_map: AreaMap
var ninja: Ninja
var mushroom: Mushroom
var camera: Camera2D
var wide_view := false
var village_exit: Node2D


func _ready() -> void:
	var gate := GATE.instantiate()
	add_child(gate)
	village_exit = gate.get_node("Village")
	village_exit.hide()
	var portal := Node2D.new()
	portal.position = village_exit.position
	portal.scale = Vector2.ONE * 0.56
	portal.draw.connect(func() -> void: FOREST_ART.gate(portal, Vector2.ZERO, true))
	add_child(portal)
	area_map = AreaMap.new(gate.region_title, gate.room_size, gate.terrain)
	area_map.view = Rect2(0, 295, gate.room_size.x, 245)

	camera = Camera2D.new()
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(camera)

	ninja = Ninja.new()
	ninja.position = START
	add_child(ninja)
	mushroom = Mushroom.new(MUSHROOM, Vector2(370, START.y), 345.0, 415.0)
	mushroom.target = ninja
	add_child(mushroom)

	var overlay := CanvasLayer.new()
	add_child(overlay)
	var hud := HUD.new()
	overlay.add_child(hud)
	var menu := MENU.new()
	overlay.add_child(menu)
	menu.bind(ninja, self)
	hud.bind(ninja, menu)
	hud.refresh("Rừng Bờ Suối · Cửa Rừng", false)
	update_camera()


func _physics_process(_delta: float) -> void:
	ninja.position.x = clampf(ninja.position.x, 15.0, VIEW.x - 15.0)
	if ninja.health.is_dead():
		ninja.respawn(START)
	area_map.discover_around(ninja.position)
	update_camera()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		wide_view = not wide_view
		update_camera()


func update_camera() -> void:
	if wide_view:
		camera.zoom = Vector2.ONE * 0.90
		camera.position = Vector2(480, 262)
	else:
		var half_width := VIEW.x / (2.0 * OPENING_ZOOM)
		camera.zoom = Vector2.ONE * OPENING_ZOOM
		camera.position = Vector2(clampf(ninja.position.x + 150.0, half_width - 32.0, VIEW.x - half_width),
			START.y + (VIEW.y * 0.5 - 458.0) / OPENING_ZOOM)
	camera.force_update_scroll()


func map_markers() -> Array[Dictionary]:
	return [{"pos": village_exit.position, "kind": "gate", "label": "Làng Đồi Gió", "always": true}]
