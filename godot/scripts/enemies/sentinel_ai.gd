class_name SentinelAI
extends RefCounted
## Patrol, detect, chase, attack, retreat, stun and boss phases.

static func make_enemy(pos: Vector2, chapter: int, difficulty: int, boss: bool, kind: String = "melee") -> Dictionary:
	var hp_scale := 1.0 + float(chapter) * 0.22 + float(difficulty - 1) * 0.35
	var base_hp := 620.0 if boss else 120.0
	return {
		"pos": pos, "home": pos, "patrol": pos + Vector2(120, 0), "patrol_dir": 1.0,
		"hp": base_hp * hp_scale, "max_hp": base_hp * hp_scale,
		"dmg": (26.0 if boss else 13.0) * (1.0 + float(difficulty - 1) * 0.3),
		"speed": 118.0 if boss else 104.0,
		"state": "patrol", "cool": 0.0, "stun": 0.0, "flash": 0.0, "bob": randf() * 6.28,
		"boss": boss, "kind": kind, "alerted": false, "summoned": false, "radial_cool": 4.0, "retreat_time": 0.0,
	}

static func update(e: Dictionary, delta: float, player_pos: Vector2, bounds: Rect2) -> Dictionary:
	var result := {"attack": false, "radial": false, "summon": false, "shoot": false, "alert": false}
	e["cool"] = max(0.0, float(e["cool"]) - delta)
	e["stun"] = max(0.0, float(e["stun"]) - delta)
	e["flash"] = max(0.0, float(e["flash"]) - delta)
	e["bob"] = float(e["bob"]) + delta * 7.0
	if float(e["stun"]) > 0.0:
		e["state"] = "stunned"
		return result
	var pos: Vector2 = e["pos"]
	var dist := pos.distance_to(player_pos)
	var hp_frac: float = float(e["hp"]) / maxf(1.0, float(e["max_hp"]))
	if bool(e["boss"]):
		e["radial_cool"] = float(e["radial_cool"]) - delta
		if hp_frac < 0.66:
			e["speed"] = 142.0
		if hp_frac < 0.34 and not bool(e["summoned"]):
			e["summoned"] = true
			result["summon"] = true
		if float(e["radial_cool"]) <= 0.0 and dist < 240.0:
			e["radial_cool"] = 4.5
			result["radial"] = true
	if not bool(e["boss"]) and hp_frac < 0.25 and float(e["retreat_time"]) <= 0.0:
		e["retreat_time"] = 1.6
	e["retreat_time"] = max(0.0, float(e["retreat_time"]) - delta)
	var speed := float(e["speed"])
	if float(e["retreat_time"]) > 0.0:
		e["state"] = "retreat"
		pos += (pos - player_pos).normalized() * speed * delta
	elif str(e.get("kind", "melee")) == "ranged" and dist < 330.0:
		e["state"] = "ranged"
		if not bool(e.get("alerted", false)):
			e["alerted"] = true
			result["alert"] = true
		if dist < 185.0:
			pos += (pos - player_pos).normalized() * speed * delta
		elif dist > 265.0:
			pos += (player_pos - pos).normalized() * speed * delta
		if float(e["cool"]) <= 0.0:
			e["cool"] = 1.7
			result["shoot"] = true
	elif dist < 68.0:
		e["state"] = "attack"
		if float(e["cool"]) <= 0.0:
			e["cool"] = 1.05
			result["attack"] = true
	elif dist < 360.0:
		e["state"] = "chase"
		if not bool(e.get("alerted", false)):
			e["alerted"] = true
			result["alert"] = true
		pos += (player_pos - pos).normalized() * speed * delta
	else:
		e["state"] = "patrol"
		var target: Vector2 = e["patrol"]
		if pos.distance_to(target) < 18.0:
			e["patrol_dir"] = -float(e["patrol_dir"])
			e["patrol"] = e["home"] + Vector2(120.0 * float(e["patrol_dir"]), 0)
			target = e["patrol"]
		pos += (target - pos).normalized() * speed * 0.45 * delta
	pos.x = clamp(pos.x, bounds.position.x + 36.0, bounds.position.x + bounds.size.x - 36.0)
	pos.y = clamp(pos.y, bounds.position.y + 60.0, bounds.position.y + bounds.size.y - 22.0)
	e["pos"] = pos
	return result
