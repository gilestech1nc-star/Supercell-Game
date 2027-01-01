class_name SaveSystem
extends RefCounted
## Offline JSON save. Corrupt or missing files fall back to defaults.

const SAVE_PATH := "user://supercell_save.json"

static func defaults() -> Dictionary:
	return {
		"version": 1,
		"has_progress": false,
		"chapter": 0,
		"chapter_unlocked": 0,
		"completed": false,
		"ng_plus": 0,
		"level": 1,
		"xp": 0,
		"shards": 0,
		"medkits": 2,
		"trust_diamond": 0,
		"trust_echo": 0,
		"ending": "",
		"settings": {"music": 0.8, "sfx": 0.9, "subtitles": true, "screen_shake": true, "difficulty": 1, "quality": 1},
	}

static func has_save() -> bool:
	var data := load_save()
	return bool(data.get("has_progress", false))

static func load_save() -> Dictionary:
	var data := defaults()
	if not FileAccess.file_exists(SAVE_PATH):
		return data
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return data
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return data
	for key in parsed.keys():
		if key == "settings" and typeof(parsed[key]) == TYPE_DICTIONARY:
			var merged: Dictionary = data["settings"]
			for skey in parsed[key].keys():
				merged[skey] = parsed[key][skey]
			data["settings"] = merged
		else:
			data[key] = parsed[key]
	return data

static func write_save(data: Dictionary) -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true

static func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
