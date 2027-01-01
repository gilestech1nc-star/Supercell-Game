class_name GameData
extends RefCounted
## Loads authored story data from res://data/chapters.json

static func load_all() -> Dictionary:
	var file := FileAccess.open("res://data/chapters.json", FileAccess.READ)
	if file == null:
		return {"chapters": [], "characters": {}}
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {"chapters": [], "characters": {}}

static func chapters() -> Array:
	return load_all().get("chapters", [])

static func characters() -> Dictionary:
	return load_all().get("characters", {})
