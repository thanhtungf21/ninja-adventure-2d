class_name AreaMap
extends RefCounted
## Explored-cell grid for one area, drawn by the map tab.

var title := ""
var size := Vector2.ZERO
var cell := Vector2(154, 135)
var columns := 0
var rows := 0
var terrain: Array[Rect2] = []
## Part of the area worth drawing on the map (skips empty sky).
var view := Rect2()
var discovered := PackedByteArray()


func _init(area_title: String, world_size: Vector2, pieces: Array[Rect2], cell_size := Vector2(154, 135)) -> void:
	title = area_title
	size = world_size
	terrain = pieces
	cell = cell_size
	view = Rect2(Vector2.ZERO, size)
	columns = ceili(size.x / cell.x)
	rows = ceili(size.y / cell.y)
	discovered.resize(columns * rows)
	discovered.fill(0)


func cell_of(point: Vector2) -> Vector2i:
	return Vector2i(clampi(floori(point.x / cell.x), 0, columns - 1), clampi(floori(point.y / cell.y), 0, rows - 1))


## Marks the cell under `point` and its neighbours as explored. Returns true if any cell was new.
func discover_around(point: Vector2) -> bool:
	var center := cell_of(point)
	var found := false
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var x := center.x + dx
			var y := center.y + dy
			if x >= 0 and x < columns and y >= 0 and y < rows and discovered[y * columns + x] == 0:
				discovered[y * columns + x] = 1
				found = true
	return found


func is_discovered(column: int, row: int) -> bool:
	return discovered[row * columns + column] == 1


func is_discovered_at(point: Vector2) -> bool:
	var at := cell_of(point)
	return is_discovered(at.x, at.y)


func explored_ratio() -> float:
	var count := 0
	for value in discovered:
		count += value
	return float(count) / float(discovered.size())


## Saved form: one character per cell ("1" explored, "0" not), row by row.
func to_save() -> String:
	var text := ""
	for value in discovered:
		text += "1" if value == 1 else "0"
	return text


## Restores explored cells. Ignored when the grid size changed since the save.
func load_save(text: String) -> void:
	if text.length() != discovered.size():
		push_warning("Save: map size changed, explored cells reset")
		return
	for index in range(discovered.size()):
		discovered[index] = 1 if text[index] == "1" else 0
