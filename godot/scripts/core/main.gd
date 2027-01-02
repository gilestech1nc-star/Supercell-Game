extends Node2D
## SUPERCELL by GilesTech Studios
## Complete 5-chapter action-adventure: splash, menu, dialogue, gameplay,
## abilities, Sentinel AI, boss, progression, settings, save/continue, ending.

var state := "splash"
var settings_return := "menu"
var dialogue_next := "play"
var time := 0.0
var splash_timer := 0.0
var shake := 0.0
var new_confirm := false

var save: Dictionary = {}
var settings: Dictionary = {}
var chapters: Array = []
var chapter_idx := 0
var level := 1
var xp := 0
var shards := 0
var medkits := 2
var trust_diamond := 0
var trust_echo := 0
var reward_given := false
var ending_text := ""

var player: PlayerController
var mission: MissionSystem
var dialogue: DialogueSystem
var audio: AudioManager
var tex: Dictionary = {}

var enemies: Array = []
var collectibles: Array = []
var effects: Array = []
var floaters: Array = []
var pending: Dictionary = {}
var diamond_pos := Vector2(430, 540)
var echo_pos := Vector2(900, 300)
var exit_pos := Vector2(1140, 590)
var boss_spawned := false
var echo_done := false
var checkpoint_pos := Vector2(170, 590)
var diamond_following := false
var diamond_zap_cool := 3.0
var interactables: Array = []
var citizens: Array = []
var projectiles: Array = []
var deaths: Array = []
var fade_alpha := 0.0
var hint_text := ""
var hint_timer := 0.0
var footstep_timer := 0.0

var joy_active := false
var joy_origin := Vector2(150, 590)
var joy_vector := Vector2.ZERO

const BOUNDS := Rect2(40, 92, 1200, 590)

func _ready() -> void:
	randomize()
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	# Initialize all game systems and textures before the first frame is drawn.
	save = SaveSystem.load_save()
	settings = save.get("settings", {})
	chapters = GameData.chapters()
	player = PlayerController.new()
	mission = MissionSystem.new()
	dialogue = DialogueSystem.new()
	audio = AudioManager.new()
	add_child(audio)
	tex["emerson"] = load("res://assets/characters/emerson.png")
	tex["diamond"] = load("res://assets/characters/diamond.png")
	tex["echo"] = load("res://assets/characters/echo.png")
	tex["sentinel"] = load("res://assets/characters/sentinel.png")
	tex["calder"] = load("res://assets/environments/calder.jpg")
	tex["logo"] = load("res://assets/branding/logo.jpg")
	tex["icon"] = load("res://icon.png")
	level = int(save.get("level", 1))
	xp = int(save.get("xp", 0))
	shards = int(save.get("shards", 0))
	medkits = int(save.get("medkits", 2))
	trust_diamond = int(save.get("trust_diamond", 0))
	trust_echo = int(save.get("trust_echo", 0))
	audio.set_volumes(float(settings.get("music", 0.8)), float(settings.get("sfx", 0.9)))
	audio.play_music("menu_music")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == "play":
		state = "pause"
		persist()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		persist()

func chapter() -> Dictionary:
	if chapters.is_empty():
		return {}
	return chapters[clamp(chapter_idx, 0, chapters.size() - 1)]

func difficulty() -> int:
	return clamp(int(settings.get("difficulty", 1)), 0, 2)

func persist() -> void:
	save["has_progress"] = true
	save["chapter"] = chapter_idx
	save["level"] = level
	save["xp"] = xp
	save["shards"] = shards
	save["medkits"] = medkits
	save["trust_diamond"] = trust_diamond
	save["trust_echo"] = trust_echo
	save["settings"] = settings
	SaveSystem.write_save(save)

func persist_settings() -> void:
	save["settings"] = settings
	SaveSystem.write_save(save)
	audio.set_volumes(float(settings.get("music", 0.8)), float(settings.get("sfx", 0.9)))

func start_new_game() -> void:
	var kept_settings: Dictionary = settings.duplicate()
	save = SaveSystem.defaults()
	settings = kept_settings
	level = 1
	xp = 0
	shards = 0
	medkits = 2
	trust_diamond = 0
	trust_echo = 0
	new_confirm = false
	start_chapter(0)

func start_chapter(idx: int) -> void:
	chapter_idx = clamp(idx, 0, chapters.size() - 1)
	reward_given = false
	boss_spawned = false
	echo_done = false
	pending.clear()
	enemies.clear()
	collectibles.clear()
	effects.clear()
	floaters.clear()
	player.reset(Vector2(170, 590), level)
	checkpoint_pos = Vector2(170, 590)
	diamond_pos = Vector2(430, 540)
	diamond_following = false
	diamond_zap_cool = 3.0
	fade_alpha = 1.0
	projectiles.clear()
	deaths.clear()
	interactables = [
		{"pos": Vector2(395, 545), "kind": "kiosk", "used": false, "label": "KIOSK"},
		{"pos": Vector2(915, 545), "kind": "shelter", "used": false, "label": "SHELTER"},
		{"pos": Vector2(640, 300), "kind": "terminal", "used": false, "label": "TERMINAL"},
	]
	citizens = [
		{"pos": Vector2(520, 620), "home": Vector2(520, 620), "phase": 0.0, "line": "Citizen: The rain is repeating yesterday."},
		{"pos": Vector2(760, 250), "home": Vector2(760, 250), "phase": 2.1, "line": "Citizen: Diamond helped our street. We trust her."},
		{"pos": Vector2(980, 620), "home": Vector2(980, 620), "phase": 4.2, "line": "Citizen: Sentinels took the archive screens."},
	]
	echo_pos = Vector2(900, 300)
	exit_pos = Vector2(1140, 590)
	var ch := chapter()
	mission.start(ch)
	diamond_following = true
	for obj in ch.get("objectives", []):
		if str(obj.get("type", "")) == "talk":
			diamond_following = false
	var spots := [Vector2(520, 250), Vector2(700, 560), Vector2(860, 430), Vector2(1020, 250), Vector2(620, 300), Vector2(1080, 470), Vector2(420, 300), Vector2(760, 220)]
	for i in range(int(ch.get("collectibles", 5))):
		collectibles.append({"pos": spots[(i + chapter_idx * 2) % spots.size()], "taken": false})
	var enemy_spots := [Vector2(820, 520), Vector2(1020, 380), Vector2(700, 250), Vector2(1120, 560), Vector2(560, 470)]
	for i in range(int(ch.get("enemies", 2))):
		var kind := "ranged" if i % 3 == 2 else "melee"
		enemies.append(SentinelAI.make_enemy(enemy_spots[i % enemy_spots.size()], chapter_idx + int(save.get("ng_plus", 0)), difficulty(), false, kind))
	persist()
	dialogue.start(ch.get("intro", []))
	dialogue_next = "play"
	state = "dialogue"
	audio.play_music("gameplay_music")
	audio.play_ambience("rain_ambience")

func finish_chapter_dialogue() -> void:
	dialogue.start(chapter().get("outro", []))
	dialogue_next = "choice" if chapter_idx == chapters.size() - 1 else "complete"
	state = "dialogue"
	audio.sfx("victory")

func apply_rewards() -> void:
	if reward_given:
		return
	reward_given = true
	gain_xp(80 + chapter_idx * 30)
	shards += 20 + chapter_idx * 5
	medkits += 1
	save["chapter_unlocked"] = max(int(save.get("chapter_unlocked", 0)), min(chapters.size() - 1, chapter_idx + 1))
	if chapter_idx == chapters.size() - 1:
		save["completed"] = true
	persist()

func gain_xp(amount: int) -> void:
	xp += amount
	while xp >= level * 100:
		xp -= level * 100
		level += 1
		player.max_hp += 12.0
		player.heal(40.0)
		add_floater(player.pos + Vector2(-40, -130), "LEVEL " + str(level) + "!", Color(1, 0.8, 0.2))

func add_floater(pos: Vector2, value: String, color: Color) -> void:
	floaters.append({"pos": pos, "text": value, "color": color, "life": 1.6})

func add_effect(pos: Vector2, color: Color, max_r: float) -> void:
	effects.append({"pos": pos, "r": 12.0, "max_r": max_r, "color": color, "life": 0.55})

func emit_event(kind: String) -> void:
	var obj := mission.current()
	if not obj.is_empty() and str(obj.get("type", "")) == kind:
		if mission.event(kind):
			after_objective()
	else:
		pending[kind] = int(pending.get(kind, 0)) + 1

func after_objective() -> void:
	checkpoint_pos = player.pos
	save["checkpoint_objective"] = mission.index
	persist()
	audio.sfx("pickup")
	add_floater(player.pos + Vector2(-90, -150), "Objective complete", Color(0.4, 1, 0.7))
	check_boss_spawn()
	while not mission.is_complete():
		var kind := str(mission.current().get("type", ""))
		if int(pending.get(kind, 0)) <= 0:
			break
		pending[kind] = int(pending[kind]) - 1
		mission.event(kind)
		check_boss_spawn()
	if mission.is_complete():
		finish_chapter_dialogue()

func check_boss_spawn() -> void:
	var obj := mission.current()
	if obj.is_empty() or str(obj.get("type", "")) != "boss" or boss_spawned:
		return
	boss_spawned = true
	enemies.append(SentinelAI.make_enemy(Vector2(980, 420), chapter_idx + int(save.get("ng_plus", 0)), difficulty(), true))
	add_floater(Vector2(860, 250), "WARDEN DETECTED", Color(1, 0.35, 0.3))
	audio.sfx("hit")
	if bool(settings.get("screen_shake", true)):
		shake = 8.0

func shield_unlocked() -> bool:
	return max(chapter_idx, int(save.get("chapter_unlocked", 0))) >= 1

func dash_unlocked() -> bool:
	return max(chapter_idx, int(save.get("chapter_unlocked", 0))) >= 2

func do_pulse() -> void:
	if state != "play" or not player.try_pulse():
		return
	audio.sfx("pulse")
	player.attack_timer = 0.35
	add_effect(player.pos, Color(0.2, 0.95, 1), 215.0)
	for e in enemies:
		if player.pos.distance_to(e["pos"]) < 215.0:
			damage_enemy(e, 24.0 + float(level) * 3.0, true)
	enemies = enemies.filter(func(e): return float(e["hp"]) > 0.0)
	if not echo_done and player.pos.distance_to(echo_pos) < 210.0:
		echo_done = true
		trust_echo += 1
		add_floater(echo_pos + Vector2(-80, -90), "MEMORY ECHO REVEALED", Color(0.5, 0.95, 1))
		emit_event("echo")

func do_burst() -> void:
	if state != "play" or not player.try_burst():
		return
	audio.sfx("burst")
	player.attack_timer = 0.3
	add_effect(player.pos + player.facing * 70.0, Color(1, 0.75, 0.25), 105.0)
	for e in enemies:
		var to_enemy: Vector2 = e["pos"] - player.pos
		if to_enemy.length() < 155.0 and (to_enemy.normalized().dot(player.facing) > 0.15 or to_enemy.length() < 72.0):
			e["pos"] = e["pos"] + to_enemy.normalized() * 26.0
			damage_enemy(e, 36.0 + float(level) * 4.0, false)
	enemies = enemies.filter(func(e): return float(e["hp"]) > 0.0)

func damage_enemy(e: Dictionary, amount: float, stun: bool) -> void:
	e["hp"] = float(e["hp"]) - amount
	e["flash"] = 0.18
	if stun:
		e["stun"] = 2.2
	add_floater(e["pos"] + Vector2(-24, -105), str(int(amount)), Color(1, 0.85, 0.3))
	if float(e["hp"]) <= 0.0 and not bool(e.get("counted", false)):
		e["counted"] = true
		gain_xp(90 if bool(e["boss"]) else 28)
		shards += 12 if bool(e["boss"]) else 4
		add_effect(e["pos"], Color(1, 0.4, 0.3), 130.0)
		deaths.append({"pos": e["pos"], "timer": 0.9, "boss": bool(e["boss"])})
		audio.sfx("enemy_death")
		emit_event("boss" if bool(e["boss"]) else "defeat")

func do_shield() -> void:
	if state == "play" and player.try_shield(shield_unlocked()):
		audio.sfx("shield")
		add_effect(player.pos, Color(0.4, 0.8, 1), 82.0)

func do_dash() -> void:
	if state == "play" and player.try_dash(dash_unlocked()):
		audio.sfx("dash")

func do_interact() -> void:
	if state != "play":
		return
	player.interact_timer = 0.4
	if player.pos.distance_to(diamond_pos) < 110.0:
		trust_diamond += 1
		diamond_following = true
		add_floater(diamond_pos + Vector2(-70, -140), "Diamond: I have your back.", Color(1, 0.85, 0.4))
		if str(mission.current().get("type", "")) == "talk":
			emit_event("talk")
	elif player.pos.distance_to(exit_pos) < 110.0:
		if str(mission.current().get("type", "")) == "reach":
			emit_event("reach")
		else:
			add_floater(exit_pos + Vector2(-100, -120), "Finish the objective first", Color.WHITE)
	elif player.pos.distance_to(echo_pos) < 160.0:
		add_floater(echo_pos + Vector2(-90, -100), "ECHO: Use PULSE here.", Color(0.5, 0.95, 1))
	else:
		for c in citizens:
			if player.pos.distance_to(c["pos"]) < 100.0:
				trust_diamond += 0
				add_floater(c["pos"] + Vector2(-150, -125), str(c["line"]), Color(0.9, 0.95, 1))
				return
		for item in interactables:
			if not bool(item["used"]) and player.pos.distance_to(item["pos"]) < 105.0:
				item["used"] = true
				if str(item["kind"]) == "shelter":
					player.heal(35.0)
					add_floater(item["pos"] + Vector2(-70, -110), "Shelter rest +35 HP", Color(0.45, 1, 0.55))
				elif str(item["kind"]) == "kiosk":
					shards += 8
					add_floater(item["pos"] + Vector2(-70, -110), "Kiosk cache +8 shards", Color(1, 0.85, 0.3))
				else:
					gain_xp(20)
					trust_echo += 1
					add_floater(item["pos"] + Vector2(-90, -110), "ECHO decoded terminal +20 XP", Color(0.5, 0.95, 1))
				audio.sfx("pickup")
				return
		hint_text = "ECHO: " + mission.label() + ". Follow the gold marker."
		hint_timer = 3.2

func do_jump() -> void:
	if state == "play" and player.try_jump():
		audio.sfx("dash")

func respawn_checkpoint() -> void:
	player.pos = checkpoint_pos
	player.hp = max(player.max_hp * 0.7, 40.0)
	player.energy = 100.0
	player.jump_height = 0.0
	player.jump_vel = 0.0
	projectiles.clear()
	for e in enemies:
		e["pos"] = e["home"]
		e["stun"] = 0.0
	effects.clear()
	fade_alpha = 1.0
	state = "play"
	audio.play_music("gameplay_music")
	audio.play_ambience("rain_ambience")

func do_medkit() -> void:
	if state != "play":
		return
	if medkits > 0 and player.hp < player.max_hp:
		medkits -= 1
		player.heal(45.0)
		audio.sfx("pickup")
		add_floater(player.pos + Vector2(-35, -130), "+45 HP", Color(0.45, 1, 0.55))
	else:
		add_floater(player.pos + Vector2(-70, -130), "No medkit needed", Color.WHITE)

func _process(delta: float) -> void:
	time += delta
	fade_alpha = max(0.0, fade_alpha - delta * 1.8)
	hint_timer = max(0.0, hint_timer - delta)
	for d in deaths:
		d["timer"] = float(d["timer"]) - delta
	deaths = deaths.filter(func(d): return float(d["timer"]) > 0.0)
	shake = max(0.0, shake - delta * 26.0)
	for fx in effects:
		fx["r"] = float(fx["r"]) + delta * 360.0
		fx["life"] = float(fx["life"]) - delta
	effects = effects.filter(func(fx): return float(fx["life"]) > 0.0)
	for f in floaters:
		f["pos"] = f["pos"] + Vector2(0, -34) * delta
		f["life"] = float(f["life"]) - delta
	floaters = floaters.filter(func(f): return float(f["life"]) > 0.0)
	if state == "splash":
		splash_timer += delta
		if splash_timer > 2.4:
			state = "menu"
	if state == "play":
		update_play(delta)
	queue_redraw()

func update_play(delta: float) -> void:
	var move := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move.y += 1.0
	if joy_active and joy_vector.length() > 0.12:
		move = joy_vector
	var sprint := Input.is_key_pressed(KEY_SHIFT)
	player.update(delta, move, sprint, BOUNDS, WorldRenderer.obstacles(chapter_idx))
	if player.moving and player.jump_height <= 0.0:
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			footstep_timer = 0.27 if sprint else 0.36
			audio.sfx("footstep", 0.35)
	for c in citizens:
		c["phase"] = float(c["phase"]) + delta * 0.55
		c["pos"] = c["home"] + Vector2(sin(float(c["phase"])) * 58.0, cos(float(c["phase"]) * 0.8) * 16.0)
	check_boss_spawn()
	var obj_type := str(mission.current().get("type", ""))
	if obj_type == "talk" and player.pos.distance_to(diamond_pos) < 92.0:
		trust_diamond += 1
		diamond_following = true
		emit_event("talk")
	if obj_type == "reach" and player.pos.distance_to(exit_pos) < 82.0:
		emit_event("reach")
	draw_arc(checkpoint_pos + Vector2(0, -8), 34.0 + sin(time * 3.0) * 5.0, 0, TAU, 40, Color(0.45, 1, 0.65, 0.8), 3.0)
	UiKit.text(self, checkpoint_pos + Vector2(-52, -58), "CHECKPOINT", 17, Color(0.55, 1, 0.7))
	for item in interactables:
		var ip: Vector2 = item["pos"]
		var col := Color(0.4, 0.45, 0.5) if bool(item["used"]) else Color(0.8, 0.45, 1)
		draw_rect(Rect2(ip.x - 26, ip.y - 74, 52, 74), Color(0.05, 0.1, 0.2, 0.92))
		draw_rect(Rect2(ip.x - 26, ip.y - 74, 52, 74), col, false, 3.0)
		draw_circle(ip + Vector2(0, -48), 9, col)
		UiKit.text(self, ip + Vector2(-34, -84), str(item["label"]), 16, col)
	for c in citizens:
		draw_sprite(tex["diamond"], c["pos"], 104, sin(float(c["phase"])) < 0.0, Color(0.75, 0.8, 0.95, 0.92))
		UiKit.text(self, c["pos"] + Vector2(-34, -112), "Citizen", 16, Color(0.85, 0.92, 1))
	for c in collectibles:
		if not bool(c["taken"]) and player.pos.distance_to(c["pos"]) < 46.0:
			c["taken"] = true
			shards += 3
			gain_xp(8)
			audio.sfx("pickup")
			add_floater(c["pos"] + Vector2(-20, -50), "+3 shards", Color(1, 0.85, 0.3))
			emit_event("collect")
	if diamond_following:
		var follow_target := player.pos - player.facing * 92.0 + Vector2(0, 26)
		var to_target := follow_target - diamond_pos
		if to_target.length() > 64.0:
			diamond_pos += to_target.normalized() * min(228.0 * delta, to_target.length())
		diamond_zap_cool -= delta
		if diamond_zap_cool <= 0.0:
			diamond_zap_cool = 3.6
			var nearest: Dictionary = {}
			var best := 270.0
			for e in enemies:
				var d := diamond_pos.distance_to(e["pos"])
				if d < best:
					best = d
					nearest = e
			if not nearest.is_empty():
				add_effect(nearest["pos"], Color(0.75, 0.45, 1), 62.0)
				add_floater(diamond_pos + Vector2(-60, -145), "Diamond zap!", Color(0.85, 0.6, 1))
				damage_enemy(nearest, 11.0 + float(trust_diamond), false)
				enemies = enemies.filter(func(e): return float(e["hp"]) > 0.0)
	# projectiles
	for pr in projectiles:
		pr["pos"] = pr["pos"] + pr["vel"] * delta
		pr["life"] = float(pr["life"]) - delta
		if float(pr["life"]) > 0.0 and pr["pos"].distance_to(player.pos + Vector2(0, -55)) < 36.0:
			pr["life"] = 0.0
			if player.airborne():
				add_floater(player.pos + Vector2(-42, -165), "Dodged!", Color(0.6, 0.98, 1))
			else:
				var dealt_p := player.take_damage(11.0)
				if dealt_p > 0.0:
					audio.sfx("hit")
					add_floater(player.pos + Vector2(-24, -130), "-" + str(int(dealt_p)), Color(1, 0.45, 0.4))
	projectiles = projectiles.filter(func(pr): return float(pr["life"]) > 0.0)
	var spawned: Array = []
	for e in enemies:
		var result := SentinelAI.update(e, delta, player.pos, BOUNDS)
		if bool(result.get("alert", false)):
			audio.sfx("enemy_alert", 0.5)
		if bool(result.get("shoot", false)):
			audio.sfx("shoot", 0.6)
			var dir: Vector2 = (player.pos + Vector2(0, -55) - (e["pos"] + Vector2(0, -80))).normalized()
			projectiles.append({"pos": e["pos"] + Vector2(0, -80), "vel": dir * 330.0, "life": 2.2})
		if bool(result.get("attack", false)) and player.airborne():
			add_floater(player.pos + Vector2(-42, -165), "Dodged!", Color(0.6, 0.98, 1))
		elif bool(result.get("attack", false)):
			var dealt := player.take_damage(float(e["dmg"]))
			if dealt > 0.0:
				audio.sfx("hit")
				if bool(settings.get("screen_shake", true)):
					shake = 6.0
				add_floater(player.pos + Vector2(-24, -130), "-" + str(int(dealt)), Color(1, 0.45, 0.4))
		if bool(result.get("radial", false)):
			add_effect(e["pos"], Color(1, 0.3, 0.25), 245.0)
			audio.sfx("pulse")
			if player.pos.distance_to(e["pos"]) < 245.0:
				player.take_damage(18.0)
		if bool(result.get("summon", false)):
			spawned.append(SentinelAI.make_enemy(e["pos"] + Vector2(-130, 60), chapter_idx, difficulty(), false))
			spawned.append(SentinelAI.make_enemy(e["pos"] + Vector2(130, 60), chapter_idx, difficulty(), false))
			add_floater(e["pos"] + Vector2(-90, -170), "WARDEN SUMMONS SENTINELS", Color(1, 0.4, 0.35))
	for e in spawned:
		enemies.append(e)
	if player.hp <= 0.0:
		state = "gameover"
		audio.sfx("defeat")
		audio.play_music("menu_music")
		audio.stop_ambience()
		persist()

# ---------- input ----------
func menu_rect(i: int) -> Rect2:
	return Rect2(80, 252 + i * 58, 360, 48)

func chapter_rect(i: int) -> Rect2:
	return Rect2(320, 142 + i * 82, 640, 64)

func back_rect() -> Rect2:
	return Rect2(80, 632, 220, 52)

func center_rect(i: int) -> Rect2:
	return Rect2(440, 300 + i * 72, 400, 56)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		handle_key(event.keycode)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				handle_press(event.position)
			else:
				handle_release()
	elif event is InputEventMouseMotion and joy_active:
		update_joy(event.position)
	elif event is InputEventScreenTouch:
		if event.pressed:
			handle_press(event.position)
		else:
			handle_release()
	elif event is InputEventScreenDrag and joy_active:
		update_joy(event.position)

func handle_key(keycode: int) -> void:
	if state == "splash":
		state = "menu"
	elif state == "dialogue" and (keycode == KEY_SPACE or keycode == KEY_ENTER or keycode == KEY_E):
		advance_dialogue()
	elif state == "play":
		match keycode:
			KEY_Q: do_pulse()
			KEY_F, KEY_J: do_burst()
			KEY_K: do_shield()
			KEY_L: do_dash()
			KEY_E: do_interact()
			KEY_H: do_medkit()
			KEY_SPACE: do_jump()
			KEY_P, KEY_ESCAPE: state = "pause"
	elif state == "pause" and (keycode == KEY_P or keycode == KEY_ESCAPE):
		state = "play"
	elif keycode == KEY_ESCAPE and state in ["settings", "chapters", "howto", "credits"]:
		state = settings_return if state == "settings" else "menu"

func update_joy(pos: Vector2) -> void:
	var diff := pos - joy_origin
	if diff.length() > 68.0:
		diff = diff.normalized() * 68.0
	joy_vector = diff / 68.0

func handle_release() -> void:
	joy_active = false
	joy_vector = Vector2.ZERO

func handle_press(pos: Vector2) -> void:
	audio.sfx("ui_click")
	match state:
		"splash":
			state = "menu"
		"menu":
			handle_menu_press(pos)
		"chapters":
			for i in range(chapters.size()):
				if chapter_rect(i).has_point(pos) and i <= int(save.get("chapter_unlocked", 0)):
					start_chapter(i)
					return
			if back_rect().has_point(pos):
				state = "menu"
		"settings":
			handle_settings_press(pos)
		"howto", "credits":
			if back_rect().has_point(pos):
				state = "menu"
		"dialogue":
			if Rect2(1080, 24, 160, 48).has_point(pos):
				dialogue.skip()
				finish_dialogue()
			else:
				advance_dialogue()
		"play":
			handle_play_press(pos)
		"pause":
			if center_rect(0).has_point(pos):
				state = "play"
			elif center_rect(1).has_point(pos):
				settings_return = "pause"
				state = "settings"
			elif center_rect(2).has_point(pos):
				start_chapter(chapter_idx)
			elif center_rect(3).has_point(pos):
				persist()
				state = "menu"
				audio.play_music("menu_music")
				audio.stop_ambience()
		"complete":
			if center_rect(0).has_point(pos) and chapter_idx < chapters.size() - 1:
				start_chapter(chapter_idx + 1)
			elif center_rect(1).has_point(pos):
				start_chapter(chapter_idx)
			elif center_rect(2).has_point(pos):
				state = "menu"
				audio.play_music("menu_music")
				audio.stop_ambience()
		"gameover":
			if center_rect(0).has_point(pos):
				respawn_checkpoint()
			elif center_rect(1).has_point(pos):
				start_chapter(chapter_idx)
			elif center_rect(2).has_point(pos):
				state = "menu"
				audio.play_music("menu_music")
		"choice":
			if Rect2(190, 400, 400, 120).has_point(pos):
				choose_ending(true)
			elif Rect2(690, 400, 400, 120).has_point(pos):
				choose_ending(false)
		"ending":
			if center_rect(0).has_point(pos):
				save["ng_plus"] = int(save.get("ng_plus", 0)) + 1
				persist()
				start_chapter(0)
			elif center_rect(1).has_point(pos):
				state = "chapters"
			elif center_rect(2).has_point(pos):
				state = "menu"
				audio.play_music("menu_music")
				audio.stop_ambience()

func handle_menu_press(pos: Vector2) -> void:
	if menu_rect(0).has_point(pos):
		if bool(save.get("has_progress", false)) and not new_confirm:
			new_confirm = true
			return
		start_new_game()
	elif menu_rect(1).has_point(pos) and bool(save.get("has_progress", false)):
		var idx: int = clampi(int(save.get("chapter", 0)), 0, chapters.size() - 1)
		start_chapter(idx)
	elif menu_rect(2).has_point(pos):
		state = "chapters"
	elif menu_rect(3).has_point(pos):
		settings_return = "menu"
		state = "settings"
	elif menu_rect(4).has_point(pos):
		state = "howto"
	elif menu_rect(5).has_point(pos):
		state = "credits"

func handle_settings_press(pos: Vector2) -> void:
	if back_rect().has_point(pos):
		state = settings_return
		return
	for i in range(6):
		var y := 178 + i * 68
		var minus := Rect2(760, y, 64, 52)
		var plus := Rect2(940, y, 64, 52)
		if not (minus.has_point(pos) or plus.has_point(pos)):
			continue
		var dir := 1.0 if plus.has_point(pos) else -1.0
		match i:
			0: settings["music"] = clamp(float(settings.get("music", 0.8)) + dir * 0.1, 0.0, 1.0)
			1: settings["sfx"] = clamp(float(settings.get("sfx", 0.9)) + dir * 0.1, 0.0, 1.0)
			2: settings["subtitles"] = not bool(settings.get("subtitles", true))
			3: settings["screen_shake"] = not bool(settings.get("screen_shake", true))
			4: settings["difficulty"] = clamp(difficulty() + int(dir), 0, 2)
			5: settings["quality"] = clamp(int(settings.get("quality", 1)) + int(dir), 0, 2)
		persist_settings()
		return

func handle_play_press(pos: Vector2) -> void:
	if Rect2(1180, 18, 76, 52).has_point(pos):
		state = "pause"
		return
	var buttons := [
		[Vector2(1160, 590), 54.0, "burst"], [Vector2(1042, 628), 44.0, "pulse"],
		[Vector2(1160, 462), 42.0, "shield"], [Vector2(1042, 500), 42.0, "dash"],
		[Vector2(928, 628), 38.0, "use"], [Vector2(928, 520), 38.0, "medkit"],
		[Vector2(1160, 356), 40.0, "jump"],
	]
	for b in buttons:
		if pos.distance_to(b[0]) <= float(b[1]):
			match str(b[2]):
				"burst": do_burst()
				"pulse": do_pulse()
				"shield": do_shield()
				"dash": do_dash()
				"use": do_interact()
				"medkit": do_medkit()
				"jump": do_jump()
			return
	if pos.x < 560.0 and pos.y > 300.0:
		joy_active = true
		joy_origin = pos
		joy_vector = Vector2.ZERO

func advance_dialogue() -> void:
	if not dialogue.advance():
		finish_dialogue()

func finish_dialogue() -> void:
	if dialogue_next == "play":
		state = "play"
	elif dialogue_next == "choice":
		state = "choice"
	else:
		apply_rewards()
		state = "complete"
		audio.play_music("menu_music")
		audio.stop_ambience()

func choose_ending(broadcast: bool) -> void:
	apply_rewards()
	if broadcast:
		trust_diamond += 2
		trust_echo += 2
		save["ending"] = "broadcast"
		ending_text = "You broadcast the archive. Calder wakes to its own memory, street by street. Diamond laughs through tears. ECHO says: 'Now everyone can choose.' The Supercell storm softens into rain."
	else:
		trust_echo += 1
		save["ending"] = "locked"
		ending_text = "You lock the archive to protect Calder from chaos. The city is safe, but quiet. Diamond asks what safety costs. ECHO keeps the key, and the question, for you."
	persist()
	state = "ending"
	audio.sfx("victory")
	audio.play_music("menu_music")
	audio.stop_ambience()

# ---------- drawing ----------
func draw_sprite(texture: Texture2D, pos: Vector2, height: float, flip: bool, modulate: Color = Color.WHITE) -> void:
	if texture == null:
		return
	var ratio: float = float(texture.get_width()) / maxf(1.0, float(texture.get_height()))
	var w: float = height * ratio
	draw_circle(pos + Vector2(0, 4), w * 0.42, Color(0, 0, 0, 0.32))
	if flip:
		draw_set_transform(pos, 0.0, Vector2(-1, 1))
		draw_texture_rect(texture, Rect2(-w * 0.5, -height, w, height), false, modulate)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture_rect(texture, Rect2(pos.x - w * 0.5, pos.y - height, w, height), false, modulate)

func _draw() -> void:
	if shake > 0.0:
		draw_set_transform(Vector2(randf_range(-shake, shake), randf_range(-shake, shake)), 0.0, Vector2.ONE)
	match state:
		"splash": draw_splash()
		"menu": draw_menu()
		"chapters": draw_chapters()
		"settings": draw_settings()
		"howto": draw_howto()
		"credits": draw_credits()
		"dialogue":
			draw_game()
			draw_dialogue()
		"play", "pause":
			draw_game()
			if state == "pause":
				draw_pause()
		"complete": draw_complete()
		"gameover": draw_gameover()
		"choice": draw_choice()
		"ending": draw_ending()
	if fade_alpha > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, fade_alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_bg() -> void:
	draw_texture_rect(tex["calder"], Rect2(0, 0, 1280, 720), false)
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.06, 0.12, 0.42))

func draw_splash() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.01, 0.03, 0.07))
	draw_texture_rect(tex["logo"], Rect2(460, 90, 360, 360), false)
	UiKit.text(self, Vector2(455, 520), "GilesTech Studios", 42, Color.WHITE)
	UiKit.text(self, Vector2(520, 580), "presents", 28, Color(0.5, 0.9, 1))
	UiKit.text(self, Vector2(500, 665), "Tap to continue", 24, Color(1, 0.8, 0.3))

func draw_menu() -> void:
	draw_bg()
	draw_rect(Rect2(0, 0, 560, 720), Color(0.02, 0.07, 0.14, 0.78))
	UiKit.text(self, Vector2(72, 105), "SUPERCELL", 76, Color(1, 0.78, 0.18))
	UiKit.text(self, Vector2(78, 148), "Calder, 2038  •  A Giles Tech action-adventure", 24, Color(0.65, 0.95, 1))
	UiKit.text(self, Vector2(78, 190), "Guest profile  •  Level " + str(level) + "  •  " + str(shards) + " shards", 22, Color.WHITE)
	var labels := ["NEW GAME" if not new_confirm else "TAP AGAIN: OVERWRITE", "CONTINUE", "CHAPTERS", "SETTINGS", "HOW TO PLAY", "CREDITS"]
	for i in range(labels.size()):
		var enabled := i != 1 or bool(save.get("has_progress", false))
		UiKit.button(self, menu_rect(i), labels[i], i == 0, enabled)
	draw_sprite(tex["emerson"], Vector2(820, 665), 520, false)
	draw_sprite(tex["diamond"], Vector2(1025, 665), 500, false)
	draw_sprite(tex["echo"], Vector2(930, 250 + sin(time * 2.0) * 10.0), 150, false)
	UiKit.text(self, Vector2(80, 700), "Offline story  •  Touch + keyboard  •  v1.0.0", 20, Color(0.8, 0.9, 1))

func draw_chapters() -> void:
	draw_bg()
	UiKit.panel(self, Rect2(260, 55, 760, 610), Color(0.02, 0.08, 0.16, 0.92))
	UiKit.text(self, Vector2(520, 112), "CHAPTERS", 44, Color(1, 0.8, 0.25))
	for i in range(chapters.size()):
		var unlocked := i <= int(save.get("chapter_unlocked", 0))
		var ch: Dictionary = chapters[i]
		UiKit.button(self, chapter_rect(i), str(ch.get("title", "")) if unlocked else "LOCKED", i == chapter_idx, unlocked)
		if unlocked:
			UiKit.text(self, chapter_rect(i).position + Vector2(22, 58), str(ch.get("location", "")) + "  •  Unlock: " + str(ch.get("unlock", "")), 19, Color(0.75, 0.95, 1))
	UiKit.button(self, back_rect(), "BACK", false)

func draw_settings() -> void:
	draw_bg()
	UiKit.panel(self, Rect2(240, 70, 800, 560), Color(0.02, 0.08, 0.16, 0.94))
	UiKit.text(self, Vector2(520, 135), "SETTINGS", 46, Color(1, 0.8, 0.25))
	var diff_names := ["Story", "Normal", "Hard"]
	var rows := [
		["Music volume", str(int(float(settings.get("music", 0.8)) * 100.0)) + "%"],
		["Sound volume", str(int(float(settings.get("sfx", 0.9)) * 100.0)) + "%"],
		["Subtitles", "ON" if bool(settings.get("subtitles", true)) else "OFF"],
		["Screen shake", "ON" if bool(settings.get("screen_shake", true)) else "OFF"],
		["Difficulty", diff_names[difficulty()]],
		["Graphics quality", ["Low", "Medium", "High"][clamp(int(settings.get("quality", 1)), 0, 2)]],
	]
	for i in range(rows.size()):
		var y := 178 + i * 68
		UiKit.text(self, Vector2(320, y + 36), rows[i][0], 28, Color.WHITE)
		UiKit.button(self, Rect2(760, y, 64, 52), "-", false)
		UiKit.text(self, Vector2(838, y + 36), rows[i][1], 26, Color(1, 0.85, 0.35))
		UiKit.button(self, Rect2(940, y, 64, 52), "+", false)
	UiKit.button(self, back_rect(), "BACK", true)

func draw_howto() -> void:
	draw_bg()
	UiKit.panel(self, Rect2(220, 60, 840, 590), Color(0.02, 0.08, 0.16, 0.94))
	UiKit.text(self, Vector2(470, 125), "HOW TO PLAY", 46, Color(1, 0.8, 0.25))
	var lines := [
		"Move: left joystick, WASD or arrow keys. Hold SHIFT to sprint.",
		"BURST (F/J): resonance attack in front of Emerson.",
		"PULSE (Q): reveals Memory Echoes, damages and stuns Sentinels.",
		"SHIELD (K): unlocks in Chapter 2. Blocks damage.",
		"DASH (L): unlocks in Chapter 3. Fast phase movement.",
		"USE (E): talk to Diamond, use gates and echoes.",
		"MEDKIT (H): heal. JUMP (Space): dodge strikes and shots.",
		"Diamond follows and zaps. Talk to citizens. USE props.",
		"Checkpoints save at every completed objective.",
		"Follow the gold marker. Complete objectives in order.",
		"Collect shards, gain XP, level up, and save automatically.",
	]
	for i in range(lines.size()):
		UiKit.text(self, Vector2(290, 190 + i * 48), lines[i], 25, Color.WHITE)
	UiKit.button(self, back_rect(), "BACK", true)

func draw_credits() -> void:
	draw_bg()
	UiKit.panel(self, Rect2(260, 70, 760, 560), Color(0.02, 0.08, 0.16, 0.94))
	UiKit.text(self, Vector2(520, 140), "CREDITS", 46, Color(1, 0.8, 0.25))
	var lines := [
		"SUPERCELL by GilesTech Studios",
		"Story world: Calder, 2038",
		"Emerson, Diamond and ECHO",
		"Engine: Godot 4  •  Language: GDScript",
		"Original characters, environment art and synthesized audio",
		"Free-first pipeline: Godot, Blender, Mixamo, Kenney.nl,",
		"OpenGameArt and Sonniss with licence checks.",
		"Working title: trademark clearance required before",
		"public commercial release.",
	]
	for i in range(lines.size()):
		UiKit.text(self, Vector2(360, 210 + i * 44), lines[i], 26, Color.WHITE)
	UiKit.button(self, back_rect(), "BACK", true)

func objective_target() -> Vector2:
	var kind := str(mission.current().get("type", ""))
	match kind:
		"talk": return diamond_pos
		"echo": return echo_pos
		"reach": return exit_pos
		"collect":
			for c in collectibles:
				if not bool(c["taken"]):
					return c["pos"]
		"defeat", "boss":
			for e in enemies:
				if float(e["hp"]) > 0.0:
					return e["pos"]
	return exit_pos

func draw_game() -> void:
	var tint_arr: Array = chapter().get("tint", [0.1, 0.2, 0.3])
	var tint := Color(float(tint_arr[0]), float(tint_arr[1]), float(tint_arr[2]))
	WorldRenderer.draw_world(self, chapter_idx, tint, time, tex["calder"], int(settings.get("quality", 1)))
	# exit gate and echo
	draw_rect(Rect2(exit_pos.x - 38, exit_pos.y - 120, 76, 120), Color(0.1, 0.8, 0.95, 0.35))
	draw_rect(Rect2(exit_pos.x - 38, exit_pos.y - 120, 76, 120), Color(0.4, 0.95, 1), false, 3.0)
	UiKit.text(self, exit_pos + Vector2(-28, -132), "EXIT", 22, Color(0.6, 0.98, 1))
	var echo_alpha := 1.0 if str(mission.current().get("type", "")) == "echo" else 0.45
	draw_arc(echo_pos + Vector2(0, -45), 58.0 + sin(time * 3.0) * 8.0, 0, TAU, 48, Color(0.3, 0.95, 1, echo_alpha), 3.0)
	draw_sprite(tex["echo"], echo_pos + Vector2(0, -18 + sin(time * 2.4) * 7.0), 82, false, Color(1, 1, 1, echo_alpha))
	for c in collectibles:
		if bool(c["taken"]):
			continue
		var p: Vector2 = c["pos"] + Vector2(0, sin(time * 3.0 + c["pos"].x) * 6.0)
		draw_circle(p, 24, Color(1, 0.78, 0.2, 0.22))
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -20), p + Vector2(14, 0), p + Vector2(0, 20), p + Vector2(-14, 0)]), Color(1, 0.82, 0.25))
	# objective marker
	if state == "play":
		var target := objective_target()
		var bob := sin(time * 4.0) * 9.0
		draw_colored_polygon(PackedVector2Array([target + Vector2(0, -150 + bob), target + Vector2(18, -122 + bob), target + Vector2(-18, -122 + bob)]), Color(1, 0.8, 0.18))
	# Diamond and ECHO companion
	draw_sprite(tex["diamond"], diamond_pos, 122, player.pos.x < diamond_pos.x)
	UiKit.text(self, diamond_pos + Vector2(-42, -132), "Diamond", 20, Color(1, 0.88, 0.45))
	var echo_companion := player.pos + Vector2(-78, -92 + sin(time * 2.6) * 8.0)
	draw_sprite(tex["echo"], echo_companion + Vector2(0, 34), 66, false)
	# enemies sorted by y with player for simple depth
	for e in enemies:
		var h := 212.0 if bool(e["boss"]) else 136.0
		var mod := Color(1, 0.55, 0.5) if float(e["flash"]) > 0.0 else Color.WHITE
		if float(e["stun"]) > 0.0:
			mod = Color(0.65, 0.9, 1)
		draw_sprite(tex["sentinel"], e["pos"] + Vector2(0, sin(float(e["bob"])) * 3.0), h, player.pos.x < e["pos"].x, mod)
		UiKit.bar(self, Rect2(e["pos"].x - 42, e["pos"].y - h - 24, 84, 10), float(e["hp"]) / max(1.0, float(e["max_hp"])), Color(1, 0.3, 0.28))
		if bool(e["boss"]):
			UiKit.text(self, e["pos"] + Vector2(-72, -h - 38), "SENTINEL WARDEN", 20, Color(1, 0.5, 0.45))
	for d in deaths:
		var frac: float = clampf(float(d["timer"]) / 0.9, 0.0, 1.0)
		var dh: float = (212.0 if bool(d["boss"]) else 136.0) * (0.45 + 0.55 * frac)
		draw_sprite(tex["sentinel"], d["pos"] + Vector2(0, (1.0 - frac) * 26.0), dh, false, Color(1, 0.6, 0.55, frac))
	for pr in projectiles:
		draw_circle(pr["pos"], 9, Color(1, 0.4, 0.85, 0.95))
		draw_circle(pr["pos"], 17, Color(1, 0.4, 0.85, 0.25))
	# player
	var pmod := Color(1, 0.55, 0.5) if player.hurt_flash > 0.0 else Color.WHITE
	var bob_y := sin(player.walk_bob) * 4.0 if player.moving else 0.0
	if player.sprinting or player.dash_time > 0.0:
		for i in range(4):
			var off := Vector2(-player.facing.x * (44.0 + i * 18.0), -96.0 + i * 22.0)
			draw_line(player.pos + off, player.pos + off - player.facing * 34.0, Color(0.4, 0.9, 1, 0.55), 3.0)
	var lean := player.facing * 12.0 if player.attack_timer > 0.0 else Vector2.ZERO
	var reach := Vector2(0, -7) if player.interact_timer > 0.0 else Vector2.ZERO
	draw_circle(player.pos + Vector2(0, 4), 26.0 - min(12.0, player.jump_height * 0.08), Color(0, 0, 0, 0.32))
	draw_sprite(tex["emerson"], player.pos + lean + reach + Vector2(0, bob_y - player.jump_height), 132.0 + (10.0 if player.attack_timer > 0.0 else 0.0), player.facing.x < 0.0, pmod)
	if player.shield_time > 0.0:
		draw_arc(player.pos + Vector2(0, -62), 76, 0, TAU, 48, Color(0.35, 0.85, 1, 0.85), 5.0)
	for fx in effects:
		var a: float = clampf(float(fx["life"]) / 0.55, 0.0, 1.0)
		var col: Color = fx["color"]
		col.a = a
		draw_arc(fx["pos"] + Vector2(0, -45), float(fx["r"]), 0, TAU, 64, col, 6.0)
	for f in floaters:
		UiKit.text(self, f["pos"], str(f["text"]), 24, f["color"])
	if state == "play" or state == "pause":
		draw_hud()

func draw_hud() -> void:
	UiKit.panel(self, Rect2(18, 14, 330, 92), Color(0.02, 0.08, 0.16, 0.82))
	UiKit.text(self, Vector2(34, 42), "EMERSON  Lv " + str(level), 23, Color.WHITE)
	UiKit.bar(self, Rect2(34, 52, 290, 18), player.hp / max(1.0, player.max_hp), Color(0.35, 0.95, 0.45))
	UiKit.bar(self, Rect2(34, 76, 290, 14), player.energy / 100.0, Color(0.25, 0.85, 1))
	UiKit.panel(self, Rect2(390, 14, 500, 72), Color(0.02, 0.08, 0.16, 0.82))
	UiKit.text(self, Vector2(412, 44), str(chapter().get("title", "")), 22, Color(1, 0.85, 0.35))
	UiKit.text(self, Vector2(412, 74), mission.label(), 23, Color.WHITE)
	UiKit.text(self, Vector2(920, 42), "Shards " + str(shards) + "   Medkits " + str(medkits), 22, Color.WHITE)
	UiKit.button(self, Rect2(1180, 18, 76, 52), "II", false)
	# joystick
	var base := joy_origin if joy_active else Vector2(150, 590)
	draw_circle(base, 72, Color(1, 1, 1, 0.13))
	draw_arc(base, 72, 0, TAU, 48, Color(1, 1, 1, 0.45), 3.0)
	draw_circle(base + joy_vector * 46.0, 34, Color(0.25, 0.85, 1, 0.72))
	# action buttons
	draw_action(Vector2(1160, 590), 54, "BURST", player.burst_cooldown <= 0.0)
	draw_action(Vector2(1042, 628), 44, "PULSE", player.pulse_cooldown <= 0.0)
	draw_action(Vector2(1160, 462), 42, "SHIELD" if shield_unlocked() else "LOCK", shield_unlocked())
	draw_action(Vector2(1042, 500), 42, "DASH" if dash_unlocked() else "LOCK", dash_unlocked())
	draw_action(Vector2(928, 628), 38, "USE", true)
	draw_action(Vector2(928, 520), 38, "HEAL", medkits > 0)
	draw_action(Vector2(1160, 356), 40, "JUMP", player.jump_height <= 0.0)
	if hint_timer > 0.0:
		UiKit.panel(self, Rect2(340, 96, 600, 44), Color(0.02, 0.08, 0.16, 0.88))
		UiKit.text(self, Vector2(362, 126), hint_text, 21, Color(0.65, 0.95, 1))

func draw_action(pos: Vector2, radius: float, label: String, ready: bool) -> void:
	var fill := Color(1, 0.72, 0.15, 0.92) if ready else Color(0.3, 0.34, 0.4, 0.82)
	draw_circle(pos, radius, fill)
	draw_arc(pos, radius, 0, TAU, 48, Color.WHITE, 3.0)
	var w := UiKit.font().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	UiKit.text(self, pos + Vector2(-w * 0.5, 7), label, 19, Color(0.06, 0.08, 0.12) if ready else Color.WHITE)

func draw_dialogue() -> void:
	draw_rect(Rect2(0, 0, 1280, 54), Color.BLACK)
	draw_rect(Rect2(0, 666, 1280, 54), Color.BLACK)
	var speaker := dialogue.speaker()
	if speaker == "Diamond":
		draw_sprite(tex["diamond"], Vector2(1080, 560), 430, true)
	elif speaker == "ECHO":
		draw_sprite(tex["echo"], Vector2(1060, 430 + sin(time * 2.0) * 9.0), 230, false)
	elif speaker == "Emerson":
		draw_sprite(tex["emerson"], Vector2(190, 560), 430, false)
	UiKit.panel(self, Rect2(90, 520, 1100, 168), Color(0.01, 0.05, 0.11, 0.94))
	var name_color := Color(0.45, 0.95, 1)
	if speaker == "Diamond":
		name_color = Color(1, 0.82, 0.35)
	elif speaker == "Emerson":
		name_color = Color(0.55, 1, 0.75)
	UiKit.text(self, Vector2(130, 568), speaker, 32, name_color)
	if bool(settings.get("subtitles", true)):
		var lines := UiKit.wrap(dialogue.text(), 78)
		for i in range(min(lines.size(), 3)):
			UiKit.text(self, Vector2(130, 612 + i * 34), lines[i], 27, Color.WHITE)
	else:
		UiKit.text(self, Vector2(130, 620), "Subtitles are off. Turn them on in Settings.", 25, Color(0.8, 0.9, 1))
	UiKit.text(self, Vector2(930, 668), "Tap to continue", 22, Color(1, 0.85, 0.4))
	UiKit.button(self, Rect2(1080, 24, 160, 48), "SKIP", false)

func draw_pause() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.62))
	UiKit.text(self, Vector2(540, 210), "PAUSED", 54, Color(1, 0.82, 0.3))
	var labels := ["RESUME", "SETTINGS", "RESTART CHAPTER", "SAVE AND MENU"]
	for i in range(labels.size()):
		UiKit.button(self, center_rect(i), labels[i], i == 0)

func draw_complete() -> void:
	draw_bg()
	draw_sprite(tex["emerson"], Vector2(300, 650), 430, false)
	draw_sprite(tex["diamond"], Vector2(980, 650), 420, true)
	UiKit.panel(self, Rect2(360, 90, 560, 560), Color(0.02, 0.08, 0.16, 0.94))
	UiKit.text(self, Vector2(455, 165), "CHAPTER COMPLETE", 40, Color(1, 0.82, 0.3))
	UiKit.text(self, Vector2(470, 220), str(chapter().get("title", "")), 25, Color.WHITE)
	UiKit.text(self, Vector2(500, 268), "Reward: XP, shards, +1 medkit", 24, Color(0.65, 0.98, 1))
	UiKit.text(self, Vector2(500, 308), "Unlocked: " + str(chapter().get("unlock", "")), 24, Color.WHITE)
	var labels := ["NEXT CHAPTER", "REPLAY CHAPTER", "MAIN MENU"]
	for i in range(labels.size()):
		UiKit.button(self, Rect2(440, 360 + i * 72, 400, 56), labels[i], i == 0, i != 0 or chapter_idx < chapters.size() - 1)

func draw_gameover() -> void:
	draw_bg()
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.25, 0.02, 0.03, 0.55))
	UiKit.text(self, Vector2(455, 220), "SIGNAL LOST", 64, Color(1, 0.45, 0.4))
	UiKit.text(self, Vector2(430, 272), "ECHO: Emerson, get up. Calder still needs you.", 26, Color.WHITE)
	UiKit.button(self, center_rect(0), "RESPAWN AT CHECKPOINT", true)
	UiKit.button(self, center_rect(1), "RESTART CHAPTER", false)
	UiKit.button(self, center_rect(2), "MAIN MENU", false)

func draw_choice() -> void:
	draw_bg()
	draw_sprite(tex["diamond"], Vector2(250, 650), 420, false)
	draw_sprite(tex["echo"], Vector2(1030, 420), 220, false)
	UiKit.panel(self, Rect2(240, 80, 800, 250), Color(0.02, 0.08, 0.16, 0.94))
	UiKit.text(self, Vector2(430, 150), "THE FINAL CHOICE", 46, Color(1, 0.82, 0.3))
	var lines := UiKit.wrap("The relay is charged. Broadcast Calder's archive to everyone, or lock it away to keep the city safe and quiet.", 62)
	for i in range(lines.size()):
		UiKit.text(self, Vector2(320, 210 + i * 36), lines[i], 27, Color.WHITE)
	UiKit.button(self, Rect2(190, 400, 400, 120), "BROADCAST ARCHIVE", true)
	UiKit.button(self, Rect2(690, 400, 400, 120), "LOCK ARCHIVE", false)

func draw_ending() -> void:
	draw_bg()
	draw_sprite(tex["emerson"], Vector2(260, 660), 460, false)
	draw_sprite(tex["diamond"], Vector2(1020, 660), 440, true)
	draw_sprite(tex["echo"], Vector2(640, 250 + sin(time * 2.0) * 9.0), 170, false)
	UiKit.panel(self, Rect2(330, 300, 620, 180), Color(0.02, 0.08, 0.16, 0.94))
	UiKit.text(self, Vector2(520, 352), "SUPERCELL", 42, Color(1, 0.82, 0.3))
	var lines := UiKit.wrap(ending_text, 58)
	for i in range(min(lines.size(), 4)):
		UiKit.text(self, Vector2(370, 392 + i * 30), lines[i], 23, Color.WHITE)
	var labels := ["NEW GAME+", "REPLAY CHAPTERS", "MAIN MENU"]
	for i in range(labels.size()):
		UiKit.button(self, Rect2(440, 505 + i * 62, 400, 50), labels[i], i == 0)
