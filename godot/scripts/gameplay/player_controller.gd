class_name PlayerController
extends RefCounted
## Emerson movement and Resonance abilities.

var pos := Vector2(180, 560)
var vel := Vector2.ZERO
var facing := Vector2.RIGHT
var hp := 100.0
var max_hp := 100.0
var energy := 100.0
var speed := 245.0
var pulse_cooldown := 0.0
var burst_cooldown := 0.0
var shield_time := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var hurt_flash := 0.0
var walk_bob := 0.0
var moving := false
var jump_height := 0.0
var jump_vel := 0.0
var sprinting := false
var attack_timer := 0.0
var interact_timer := 0.0

func reset(start: Vector2, level: int) -> void:
	pos = start
	max_hp = 100.0 + float(level - 1) * 12.0
	hp = max_hp
	energy = 100.0
	pulse_cooldown = 0.0
	burst_cooldown = 0.0
	shield_time = 0.0
	dash_time = 0.0
	dash_cooldown = 0.0
	jump_height = 0.0
	jump_vel = 0.0
	attack_timer = 0.0
	interact_timer = 0.0

func update(delta: float, move_input: Vector2, sprint: bool, bounds: Rect2, obstacles: Array) -> void:
	pulse_cooldown = max(0.0, pulse_cooldown - delta)
	burst_cooldown = max(0.0, burst_cooldown - delta)
	shield_time = max(0.0, shield_time - delta)
	dash_time = max(0.0, dash_time - delta)
	dash_cooldown = max(0.0, dash_cooldown - delta)
	hurt_flash = max(0.0, hurt_flash - delta)
	energy = min(100.0, energy + delta * 11.0)
	attack_timer = max(0.0, attack_timer - delta)
	interact_timer = max(0.0, interact_timer - delta)
	sprinting = sprint and moving
	if jump_height > 0.0 or jump_vel > 0.0:
		jump_vel -= 1500.0 * delta
		jump_height = max(0.0, jump_height + jump_vel * delta)
		if jump_height == 0.0:
			jump_vel = 0.0
	moving = move_input.length() > 0.12
	if moving:
		facing = move_input.normalized()
		walk_bob += delta * 10.0
	var mult := 1.45 if sprint else 1.0
	if dash_time > 0.0:
		mult = 3.1
	vel = move_input.normalized() * speed * mult if moving else Vector2.ZERO
	if dash_time > 0.0 and not moving:
		vel = facing * speed * mult
	pos += vel * delta
	pos.x = clamp(pos.x, bounds.position.x + 34.0, bounds.position.x + bounds.size.x - 34.0)
	pos.y = clamp(pos.y, bounds.position.y + 54.0, bounds.position.y + bounds.size.y - 20.0)
	for rect in obstacles:
		var r: Rect2 = rect
		var closest := Vector2(clamp(pos.x, r.position.x, r.position.x + r.size.x), clamp(pos.y, r.position.y, r.position.y + r.size.y))
		var diff := pos - closest
		if diff.length() < 30.0 and diff.length() > 0.01:
			pos = closest + diff.normalized() * 30.0
		elif r.has_point(pos):
			pos.y = r.position.y + r.size.y + 30.0

func try_jump() -> bool:
	if jump_height > 0.0:
		return false
	jump_vel = 560.0
	jump_height = 1.0
	return true

func airborne() -> bool:
	return jump_height > 42.0

func try_pulse() -> bool:
	if pulse_cooldown > 0.0 or energy < 25.0:
		return false
	pulse_cooldown = 2.4
	energy -= 25.0
	return true

func try_burst() -> bool:
	if burst_cooldown > 0.0 or energy < 15.0:
		return false
	burst_cooldown = 0.55
	energy -= 15.0
	return true

func try_shield(unlocked: bool) -> bool:
	if not unlocked or energy < 20.0 or shield_time > 0.0:
		return false
	shield_time = 2.6
	energy -= 20.0
	return true

func try_dash(unlocked: bool) -> bool:
	if not unlocked or dash_cooldown > 0.0 or energy < 12.0:
		return false
	dash_time = 0.22
	dash_cooldown = 1.1
	energy -= 12.0
	return true

func take_damage(amount: float) -> float:
	if shield_time > 0.0 or dash_time > 0.0:
		return 0.0
	hp = max(0.0, hp - amount)
	hurt_flash = 0.25
	return amount

func heal(amount: float) -> void:
	hp = min(max_hp, hp + amount)
