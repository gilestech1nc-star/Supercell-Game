class_name DialogueSystem
extends RefCounted
var lines: Array = []
var index := 0
var active := false

func start(new_lines: Array) -> void:
	lines = new_lines
	index = 0
	active = lines.size() > 0

func speaker() -> String:
	return "" if not active or index >= lines.size() else str(lines[index][0])

func text() -> String:
	return "" if not active or index >= lines.size() else str(lines[index][1])

func advance() -> bool:
	index += 1
	if index >= lines.size():
		active = false
		return false
	return true

func skip() -> void:
	active = false
	index = lines.size()
