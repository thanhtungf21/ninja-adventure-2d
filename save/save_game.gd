class_name SaveGame
extends RefCounted
## Reads and writes the progress file as JSON. Missing or broken files read as an empty save.

const VERSION := 1

## Tests point this at their own file so they never touch the player's save.
static var path := "user://save.json"


static func exists() -> bool:
	return FileAccess.file_exists(path)


## Writes to a temporary file first, so a failed write leaves the previous save intact.
static func write(data: Dictionary) -> bool:
	data["version"] = VERSION
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_warning("Save: cannot write %s (%s)" % [temp, error_string(FileAccess.get_open_error())])
		return false
	file.store_string(JSON.stringify(data, "\t"))
	var failed := file.get_error() != OK
	file.close()
	if failed:
		push_warning("Save: writing %s failed" % temp)
		DirAccess.remove_absolute(temp)
		return false
	var moved := DirAccess.rename_absolute(temp, path)
	if moved != OK:
		push_warning("Save: cannot replace %s (%s)" % [path, error_string(moved)])
		return false
	return true


## Returns the saved data, or {} when there is no usable save.
static func read() -> Dictionary:
	if not exists():
		return {}
	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	if json.parse(text) != OK:
		push_warning("Save: %s is not valid JSON (line %d: %s), starting fresh" %
			[path, json.get_error_line(), json.get_error_message()])
		return {}
	var parsed: Variant = json.data
	if not parsed is Dictionary:
		push_warning("Save: %s is not valid JSON, starting fresh" % path)
		return {}
	if int(parsed.get("version", 0)) != VERSION:
		push_warning("Save: version %s not supported, starting fresh" % str(parsed.get("version")))
		return {}
	return parsed


static func erase() -> void:
	if exists():
		DirAccess.remove_absolute(path)
