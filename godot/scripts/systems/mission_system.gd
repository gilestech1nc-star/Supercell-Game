class_name MissionSystem
extends RefCounted
var objectives: Array = []
var index := 0
var progress := 0

func start(chapter: Dictionary) -> void:
	objectives = chapter.get("objectives", [])
	index = 0
	progress = 0

func current() -> Dictionary:
	return {} if index >= objectives.size() else objectives[index]

func label() -> String:
	var obj := current()
	if obj.is_empty():
		return "Chapter complete"
	var need := int(obj.get("count", 1))
	if need > 1:
		return str(obj.get("label", "")) + "  " + str(progress) + "/" + str(need)
	return str(obj.get("label", ""))

func is_complete() -> bool:
	return index >= objectives.size()

func event(kind: String, amount: int = 1) -> bool:
	var obj := current()
	if obj.is_empty() or str(obj.get("type", "")) != kind:
		return false
	progress += amount
	if progress >= int(obj.get("count", 1)):
		index += 1
		progress = 0
		return true
	return false
