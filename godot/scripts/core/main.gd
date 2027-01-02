extends Node3D
## SUPERCELL: Calder 2038 - complete 3D action-adventure entry point.

const BOUNDS := Rect2(-24, -24, 48, 48)
const SCREEN_LANDSCAPE := 1

var state := "splash"
var time := 0.0
var splash_timer := 0.0
var splash_root: Control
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
var mission: MissionSystem
var dialogue: DialogueSystem
var audio: AudioManager
var player_body: CharacterBody3D
var player_model: Node3D
var player_hp := 100.0
var player_energy := 100.0
var shield_time := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var burst_cooldown := 0.0
var pulse_cooldown := 0.0
var jump_vel := 0.0
var checkpoint_pos := Vector3(0, 1, 12)
var diamond_pos := Vector3(-4, 1, 10)
var diamond_model: Node3D
var diamond_following := false
var echo_pos := Vector3(12, 1.2, -8)
var exit_pos := Vector3(18, 0, -18)
var enemies: Array = []
var collectibles: Array = []
var boss_spawned := false
var dialogue_next := "play"
var interactables: Array = []
var citizens: Array = []
var projectiles: Array = []
var deaths: Array = []
var joy_active := false
var joy_vector := Vector2.ZERO
var joy_origin := Vector2(150, 590)
var ui: CanvasLayer
var hud: Control
var menu_root: Control
var chapters_root: Control
var howto_root: Control
var credits_root: Control
var dialogue_root: Control
var pause_root: Control
var complete_root: Control
var settings_root: Control
var ending_root: Control
var gameover_root: Control
var choice_root: Control
var sprinting := false
var spring: SpringArm3D
var camera: Camera3D
var camera_yaw := 0.0
var camera_pitch := -18.0

func _ready() -> void:
	randomize()
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	save = SaveSystem.load_save()
	settings = save.get("settings", {})
	chapters = GameData.chapters()
	mission = MissionSystem.new()
	dialogue = DialogueSystem.new()
	audio = AudioManager.new()
	add_child(audio)
	level = int(save.get("level", 1))
	xp = int(save.get("xp", 0))
	shards = int(save.get("shards", 0))
	medkits = int(save.get("medkits", 2))
	trust_diamond = int(save.get("trust_diamond", 0))
	trust_echo = int(save.get("trust_echo", 0))
	audio.set_volumes(float(settings.get("music", 0.8)), float(settings.get("sfx", 0.9)))
	create_world()
	create_actors()
	create_ui()
	audio.play_music("menu_music")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == "play":
		state = "pause"
		show_only(pause_root)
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
	start_chapter(0)

func start_chapter(idx: int) -> void:
	chapter_idx = clamp(idx, 0, chapters.size() - 1)
	reward_given = false
	boss_spawned = false
	player_hp = 100.0 + float(level - 1) * 12.0
	player_energy = 100.0
	player_body.position = Vector3(0, 1, 12)
	checkpoint_pos = player_body.position
	mission.start(chapter())
	clear_dynamic()
	spawn_collectibles()
	spawn_enemies()
	dialogue.start(chapter().get("intro", []))
	dialogue_next = "play"
	state = "dialogue"
	update_dialogue_ui()
	show_only(dialogue_root)
	audio.play_music("gameplay_music")
	audio.play_ambience("rain_ambience")
	persist()

func finish_chapter_dialogue() -> void:
	dialogue.start(chapter().get("outro", []))
	dialogue_next = "choice" if chapter_idx == chapters.size() - 1 else "complete"
	state = "dialogue"
	update_dialogue_ui()
	show_only(dialogue_root)
	audio.sfx("victory")

func apply_rewards() -> void:
	if reward_given:
		return
	reward_given = true
	xp += 80 + chapter_idx * 30
	while xp >= level * 100:
		xp -= level * 100
		level += 1
	shards += 20 + chapter_idx * 5
	medkits += 1
	save["chapter_unlocked"] = max(int(save.get("chapter_unlocked", 0)), min(chapters.size() - 1, chapter_idx + 1))
	if chapter_idx == chapters.size() - 1:
		save["completed"] = true
	persist()
	update_complete_ui()
	show_only(complete_root)
	state = "complete"

func emit_event(kind: String) -> void:
	if mission.event(kind):
		checkpoint_pos = player_body.position
		persist()
		if mission.is_complete():
			finish_chapter_dialogue()

func create_world() -> void:
	var env := WorldEnvironment.new()
	var world := Environment.new()
	world.background_mode = Environment.BG_COLOR
	world.background_color = Color(0.018, 0.045, 0.09)
	world.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	world.ambient_light_color = Color(0.28, 0.38, 0.55)
	world.ambient_light_energy = 0.42
	world.fog_enabled = true
	world.fog_light_color = Color(0.12, 0.22, 0.32)
	world.fog_density = 0.012
	world.volumetric_fog_enabled = int(settings.get("quality", 1)) >= 2
	world.glow_enabled = int(settings.get("quality", 1)) >= 1
	world.glow_intensity = 0.18
	world.glow_bloom = 0.08
	world.ssao_enabled = int(settings.get("quality", 1)) >= 2
	world.ssao_radius = 1.6
	world.ssao_intensity = 1.4
	env.environment = world
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -32, 0)
	sun.light_color = Color(0.72, 0.82, 1.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = int(settings.get("quality", 1)) >= 1
	sun.shadow_bias = 0.08
	add_child(sun)

	create_box(Vector3(0, -0.5, 0), Vector3(55, 1, 55), Color(0.055, 0.07, 0.09), true)
	create_box(Vector3(0, 0.018, 0), Vector3(52, 0.03, 10), Color(0.09, 0.105, 0.12), false)
	create_box(Vector3(0, 0.02, 0), Vector3(10, 0.04, 52), Color(0.08, 0.095, 0.11), false)
	for z in range(-20, 21, 4):
		create_box(Vector3(-2.5, 0.025, z), Vector3(0.12, 0.01, 1.7), Color(0.9, 0.62, 0.12), false)
	for x in range(-20, 21, 4):
		create_box(Vector3(x, 0.026, -2.5), Vector3(1.7, 0.01, 0.12), Color(0.2, 0.78, 0.9), false)

	var building_positions := [
		Vector3(-15, 6, -15), Vector3(15, 7, -15), Vector3(-15, 5, 15),
		Vector3(15, 8, 15), Vector3(-24, 12, 0), Vector3(24, 10, 0),
	]
	var i := 0
	for pos in building_positions:
		var tint := Color(0.12, 0.14, 0.17) if i % 2 == 0 else Color(0.09, 0.16, 0.20)
		create_box(pos, Vector3(9, float(pos.y) * 2.0, 9), tint, true)
		add_windows(pos, i)
		i += 1

	create_box(Vector3(-10, 1.3, 8), Vector3(5, 2.6, 3), Color(0.18, 0.12, 0.09), true)
	create_box(Vector3(-10, 3.0, 8), Vector3(5.4, 0.18, 3.4), Color(0.95, 0.48, 0.12), false)
	create_box(Vector3(10, 1.1, 8), Vector3(7, 2.2, 2.2), Color(0.08, 0.22, 0.25), true)
	for x in range(-20, 21, 5):
		create_streetlight(Vector3(x, 0, 5 if x % 2 == 0 else -5), i)
		i += 1

	var billboard_mat := StandardMaterial3D.new()
	billboard_mat.albedo_color = Color(0.05, 0.75, 0.9)
	billboard_mat.emission_enabled = true
	billboard_mat.emission = Color(0.05, 0.75, 0.9)
	billboard_mat.emission_energy_multiplier = 2.0
	create_box(Vector3(18, 4.5, -18), Vector3(5, 2.2, 0.2), Color(0.05, 0.75, 0.9), false).material_override = billboard_mat
	if int(settings.get("quality", 1)) >= 1:
		var rain := GPUParticles3D.new()
		rain.amount = 900 if int(settings.get("quality", 1)) >= 2 else 450
		rain.lifetime = 1.8
		rain.position = Vector3(0, 12, 0)
		var draw := QuadMesh.new()
		draw.size = Vector2(0.025, 0.55)
		rain.draw_pass_1 = draw
		var process := ParticleProcessMaterial.new()
		process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		process.emission_box_extents = Vector3(28, 1, 28)
		process.direction = Vector3(-0.15, -1, 0)
		process.spread = 4.0
		process.initial_velocity_min = 18.0
		process.initial_velocity_max = 24.0
		process.gravity = Vector3(0, -2, 0)
		process.scale_min = 0.7
		process.scale_max = 1.2
		rain.process_material = process
		rain.local_coords = false
		add_child(rain)

func create_box(pos: Vector3, size: Vector3, color: Color, collision: bool) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.65
	mat.metallic = 0.15 if collision else 0.05
	mesh.material_override = mat
	mesh.position = pos
	add_child(mesh)
	if collision:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.position = pos
		add_child(body)
		body.add_child(shape)
	return mesh

func add_windows(pos: Vector3, seed: int) -> void:
	for y in range(2, int(pos.y * 2.0), 3):
		for x in range(-3, 4, 2):
			var window := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(0.8, 1.0, 0.08)
			window.mesh = box
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.05, 0.18, 0.25)
			mat.emission_enabled = true
			mat.emission = Color(0.2, 0.65, 0.85)
			mat.emission_energy_multiplier = 1.2 if (x + y + seed) % 3 == 0 else 0.25
			window.material_override = mat
			window.position = pos + Vector3(x, y - pos.y + 1.0, -4.55)
			add_child(window)

func create_streetlight(pos: Vector3, seed: int) -> void:
	create_cylinder(pos + Vector3(0, 1.8, 0), 0.08, 3.6, Color(0.16, 0.19, 0.22))
	var lamp := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	lamp.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.85, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.45, 0.85, 1.0)
	mat.emission_energy_multiplier = 3.0
	lamp.material_override = mat
	lamp.position = pos + Vector3(0, 3.7, 0)
	add_child(lamp)
	var light := OmniLight3D.new()
	light.position = pos + Vector3(0, 3.5, 0)
	light.light_color = Color(0.45, 0.85, 1.0)
	light.light_energy = 1.1
	light.omni_range = 5.5
	light.shadow_enabled = int(settings.get("quality", 1)) >= 2
	add_child(light)

func create_cylinder(pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	mesh.mesh = cylinder
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.25
	mesh.material_override = mat
	mesh.position = pos
	add_child(mesh)
	return mesh

func create_actors() -> void:
	player_body = CharacterBody3D.new()
	player_body.name = "Emerson"
	player_body.position = Vector3(0, 1, 12)
	add_child(player_body)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	player_body.add_child(collision)
	player_model = load_character("emerson")
	player_body.add_child(player_model)

	spring = SpringArm3D.new()
	spring.spring_length = 7.0
	spring.margin = 0.35
	spring.rotation_degrees = Vector3(camera_pitch, 0, 0)
	player_body.add_child(spring)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 55.0
	spring.add_child(camera)

	var diamond_body := Node3D.new()
	diamond_body.name = "Diamond"
	diamond_body.position = diamond_pos
	add_child(diamond_body)
	diamond_model = load_character("diamond")
	diamond_body.add_child(diamond_model)

func load_character(kind: String) -> Node3D:
	var path := "res://assets/models/" + kind + ".glb"
	if not ResourceLoader.exists(path):
		return Node3D.new()
	var packed := load(path)
	var instance: Node3D = packed.instantiate()
	instance.scale = Vector3.ONE
	return instance

func clear_dynamic() -> void:
	for item in collectibles:
		if item.get("node") is Node:
			item["node"].queue_free()
	collectibles.clear()
	for item in enemies:
		if item.get("node") is Node:
			item["node"].queue_free()
	enemies.clear()
	projectiles.clear()
	deaths.clear()
	interactables.clear()
	citizens.clear()

func spawn_collectibles() -> void:
	var spots := [
		Vector3(-8, 1, 6), Vector3(8, 1, 4), Vector3(14, 1, -5),
		Vector3(-14, 1, -8), Vector3(4, 1, -14), Vector3(-5, 1, -18),
		Vector3(17, 1, 10), Vector3(-18, 1, 14),
	]
	var count := int(chapter().get("collectibles", 5))
	for i in range(count):
		var pos: Vector3 = spots[(i + chapter_idx * 2) % spots.size()]
		var node := create_crystal(pos)
		collectibles.append({"node": node, "pos": pos, "taken": false})

func create_crystal(pos: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.28
	mesh.height = 0.56
	node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.65, 0.18)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.45, 0.08)
	mat.emission_energy_multiplier = 2.5
	mat.roughness = 0.18
	node.material_override = mat
	node.position = pos
	add_child(node)
	return node

func spawn_enemies() -> void:
	var spots := [
		Vector3(8, 1, 8), Vector3(-8, 1, 4), Vector3(12, 1, -12),
		Vector3(-12, 1, -10), Vector3(16, 1, 0), Vector3(-16, 1, 8),
	]
	var count := int(chapter().get("enemies", 2))
	for i in range(count):
		spawn_sentinel(spots[i % spots.size()], false)
	var needs_boss := chapter_idx >= 3
	if needs_boss:
		spawn_sentinel(Vector3(18, 1, -18), true)

func spawn_sentinel(pos: Vector3, boss: bool) -> void:
	var body := CharacterBody3D.new()
	body.position = pos
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42 if boss else 0.34
	shape.height = 1.8 if boss else 1.5
	collision.shape = shape
	collision.position.y = 0.85
	body.add_child(collision)
	var model := load_character("sentinel")
	model.scale = Vector3.ONE * (1.28 if boss else 1.0)
	body.add_child(model)
	add_child(body)
	var hp_scale := 1.0 + chapter_idx * 0.22 + difficulty() * 0.35
	var hp := (620.0 if boss else 120.0) * hp_scale
	enemies.append({"node": body, "model": model, "hp": hp, "max_hp": hp, "cool": randf_range(0.5, 1.5), "boss": boss, "stun": 0.0})

func respawn_checkpoint() -> void:
	player_hp = 100.0 + float(level - 1) * 12.0
	player_energy = 100.0
	player_body.position = checkpoint_pos
	state = "play"
	show_only(hud)
	audio.play_music("gameplay_music")

func do_jump() -> void:
	if player_body.is_on_floor():
		jump_vel = 6.2

func do_pulse() -> void:
	if pulse_cooldown > 0.0 or player_energy < 25.0:
		return
	pulse_cooldown = 2.4
	player_energy -= 25.0
	audio.sfx("pulse")
	for enemy in enemies:
		var dist: float = enemy["node"].position.distance_to(player_body.position)
		if dist < 4.5:
			damage_enemy(enemy, 35.0)
	var obj := mission.current()
	if str(obj.get("type", "")) == "echo" and player_body.position.distance_to(echo_pos) < 5.0:
		emit_event("echo")

func do_burst() -> void:
	if burst_cooldown > 0.0 or player_energy < 15.0:
		return
	burst_cooldown = 0.55
	player_energy -= 15.0
	audio.sfx("burst")
	var forward := -player_body.global_transform.basis.z
	for enemy in enemies:
		var to_enemy: Vector3 = enemy["node"].position - player_body.position
		if to_enemy.length() < 4.0 and forward.dot(to_enemy.normalized()) > 0.15:
			damage_enemy(enemy, 42.0)

func do_shield() -> void:
	if chapter_idx < 1 or player_energy < 20.0 or shield_time > 0.0:
		return
	shield_time = 2.6
	player_energy -= 20.0
	audio.sfx("shield")

func do_dash() -> void:
	if chapter_idx < 2 or dash_cooldown > 0.0 or player_energy < 12.0:
		return
	dash_time = 0.22
	dash_cooldown = 1.1
	player_energy -= 12.0
	audio.sfx("dash")

func do_interact() -> void:
	var obj := mission.current()
	if str(obj.get("type", "")) == "talk" and player_body.position.distance_to(diamond_pos) < 3.0:
		trust_diamond += 1
		diamond_following = true
		emit_event("talk")
	if str(obj.get("type", "")) == "reach" and player_body.position.distance_to(exit_pos) < 3.5:
		emit_event("reach")

func damage_enemy(enemy: Dictionary, amount: float) -> void:
	enemy["hp"] = max(0.0, float(enemy["hp"]) - amount)
	enemy["stun"] = 0.3
	if float(enemy["hp"]) <= 0.0:
		var pos: Vector3 = enemy["node"].position
		deaths.append({"pos": pos, "boss": bool(enemy["boss"]), "timer": 0.9})
		enemy["node"].queue_free()
		audio.sfx("enemy_death")
		emit_event("boss" if bool(enemy["boss"]) else "defeat")
	enemies = enemies.filter(func(item): return float(item["hp"]) > 0.0)

func _process(delta: float) -> void:
	time += delta
	shield_time = max(0.0, shield_time - delta)
	dash_time = max(0.0, dash_time - delta)
	dash_cooldown = max(0.0, dash_cooldown - delta)
	burst_cooldown = max(0.0, burst_cooldown - delta)
	pulse_cooldown = max(0.0, pulse_cooldown - delta)
	player_energy = min(100.0, player_energy + delta * 11.0)
	if state == "splash":
		splash_timer += delta
		if splash_timer > 2.2:
			state = "menu"
			show_only(splash_root)
	elif state == "play":
		update_play(delta)
	elif state == "dialogue":
		update_companions(delta)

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
	if joy_active:
		move = joy_vector

	sprinting = Input.is_key_pressed(KEY_SHIFT) or move.length() > 0.98
	var world_move := Vector3.ZERO
	if move.length() > 0.12:
		move = move.normalized()
		var forward := Vector3(-sin(camera_yaw), 0, -cos(camera_yaw))
		var right := Vector3(cos(camera_yaw), 0, -sin(camera_yaw))
		world_move = (right * move.x + forward * -move.y).normalized()
	var speed := 6.4 if sprinting else 4.2
	if dash_time > 0.0:
		speed = 14.0
	player_body.velocity.x = world_move.x * speed
	player_body.velocity.z = world_move.z * speed
	if not player_body.is_on_floor():
		player_body.velocity.y -= 20.0 * delta
	else:
		player_body.velocity.y = -1.0
		if jump_vel > 0.0:
			player_body.velocity.y = jump_vel
			jump_vel = 0.0
	player_body.move_and_slide()
	player_body.position.x = clamp(player_body.position.x, -24.0, 24.0)
	player_body.position.z = clamp(player_body.position.z, -24.0, 24.0)
	if world_move.length() > 0.1:
		player_body.rotation.y = atan2(world_move.x, world_move.z)
		play_character_anim(player_model, "Run" if sprinting else "Walk")
	else:
		play_character_anim(player_model, "Idle")

	update_camera(delta)
	update_collectibles()
	update_companions(delta)
	update_enemies(delta)
	update_objectives()
	update_hud()

	if player_hp <= 0.0:
		state = "gameover"
		show_only(gameover_root)
		audio.sfx("defeat")
		audio.stop_ambience()

func update_camera(delta: float) -> void:
	spring.position = Vector3(0, 1.2, 0)
	spring.rotation_degrees = Vector3(camera_pitch, camera_yaw, 0)
	camera_yaw = lerp(camera_yaw, camera_yaw, 1.0)

func update_collectibles() -> void:
	for item in collectibles:
		if bool(item["taken"]):
			continue
		var node: MeshInstance3D = item["node"]
		node.rotation.y += 0.025
		node.position.y = float(item["pos"].y) + sin(time * 3.0 + node.position.x) * 0.12
		if player_body.position.distance_to(node.position) < 1.5:
			item["taken"] = true
			node.queue_free()
			shards += 3
			xp += 8
			audio.sfx("pickup")
			emit_event("collect")

func update_companions(delta: float) -> void:
	if diamond_model == null:
		return
	var diamond_body: Node3D = diamond_model.get_parent()
	if diamond_following:
		var target := player_body.position - player_body.global_transform.basis.z * 2.2
		var offset: Vector3 = target - diamond_body.position
		if offset.length() > 0.8:
			diamond_body.position += offset.normalized() * min(delta * 2.8, offset.length())
			diamond_body.rotation.y = atan2(offset.x, offset.z)
			play_character_anim(diamond_model, "Walk")
		else:
			play_character_anim(diamond_model, "Idle")
	else:
		diamond_pos = diamond_body.position

func update_enemies(delta: float) -> void:
	for enemy in enemies:
		enemy["cool"] = max(0.0, float(enemy["cool"]) - delta)
		enemy["stun"] = max(0.0, float(enemy["stun"]) - delta)
		if float(enemy["stun"]) > 0.0:
			continue
		var body: CharacterBody3D = enemy["node"]
		var diff := player_body.position - body.position
		diff.y = 0.0
		if diff.length() < 14.0:
			var dir := diff.normalized()
			var speed := 2.7 if bool(enemy["boss"]) else 2.1
			body.velocity.x = dir.x * speed
			body.velocity.z = dir.z * speed
			body.move_and_slide()
			body.rotation.y = atan2(dir.x, dir.z)
			play_character_anim(enemy["model"], "Run")
			if diff.length() < 1.8 and float(enemy["cool"]) <= 0.0:
				enemy["cool"] = 1.2
				var damage := 18.0 if bool(enemy["boss"]) else 12.0
				if shield_time <= 0.0:
					player_hp -= damage
				else:
					player_hp -= damage * 0.25
				audio.sfx("hit")

func update_objectives() -> void:
	var obj := mission.current()
	var kind := str(obj.get("type", ""))
	if kind == "talk" and player_body.position.distance_to(diamond_pos) < 2.8:
		do_interact()
	if kind == "reach" and player_body.position.distance_to(exit_pos) < 3.0:
		do_interact()
	if kind == "echo" and player_body.position.distance_to(echo_pos) < 3.0:
		pass

func play_character_anim(model: Node3D, preferred: String) -> void:
	if model == null:
		return
	var players := model.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		return
	var player_anim: AnimationPlayer = players[0]
	var names: Array = player_anim.get_animation_list()
	var target := ""
	for name in names:
		if str(name).findn(preferred) >= 0:
			target = str(name)
			break
	if target == "" and names.size() > 0:
		target = str(names[0])
	if target != "" and player_anim.current_animation != target:
		player_anim.play(target)

func create_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)

	splash_root = Control.new()
	splash_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(splash_root)
	add_full_background(splash_root, Color(0.01, 0.03, 0.07, 1.0))
	var splash_icon := TextureRect.new()
	splash_icon.texture = load("res://icon.png")
	splash_icon.position = Vector2(460, 70)
	splash_icon.size = Vector2(360, 360)
	splash_icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	splash_root.add_child(splash_icon)
	add_label(splash_root, "GilesTech Studios", Vector2(430, 470), 42, Color.WHITE)
	add_label(splash_root, "SUPERCELL: CALDER 2038", Vector2(430, 530), 30, Color(0.45, 0.92, 1.0))

	menu_root = Control.new()
	menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(menu_root)
	add_full_background(menu_root)

	var brand := TextureRect.new()
	brand.texture = load("res://icon.png")
	brand.position = Vector2(760, 90)
	brand.size = Vector2(330, 330)
	brand.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	menu_root.add_child(brand)
	add_label(menu_root, "SUPERCELL", Vector2(70, 62), 68, Color(1.0, 0.75, 0.18))
	add_label(menu_root, "CALDER 2038", Vector2(74, 138), 32, Color(0.45, 0.92, 1.0))
	add_label(menu_root, "GilesTech Studios", Vector2(76, 180), 20, Color.WHITE)
	var menu_box := VBoxContainer.new()
	menu_box.position = Vector2(72, 240)
	menu_box.size = Vector2(430, 390)
	menu_box.add_theme_constant_override("separation", 12)
	menu_root.add_child(menu_box)
	add_menu_button(menu_box, "NEW GAME", _menu_new_game)
	add_menu_button(menu_box, "CONTINUE", _menu_continue, bool(save.get("has_progress", false)))
	add_menu_button(menu_box, "CHAPTERS", _menu_chapters)
	add_menu_button(menu_box, "SETTINGS", _menu_settings)
	add_menu_button(menu_box, "HOW TO PLAY", _menu_howto)
	add_menu_button(menu_box, "CREDITS", _menu_credits)

	chapters_root = create_overlay_panel()
	ui.add_child(chapters_root)
	chapters_root.visible = false
	add_label(chapters_root, "CHAPTERS", Vector2(500, 70), 46, Color(1, 0.82, 0.3))
	for i in range(chapters.size()):
		var ch: Dictionary = chapters[i]
		var unlocked := i <= int(save.get("chapter_unlocked", 0))
		var chapter_button := Button.new()
		chapter_button.position = Vector2(300, 140 + i * 78)
		chapter_button.size = Vector2(680, 58)
		chapter_button.text = str(ch.get("title", "")) if unlocked else "LOCKED"
		chapter_button.disabled = not unlocked
		chapter_button.pressed.connect(start_chapter.bind(i))
		chapters_root.add_child(chapter_button)
	add_center_button(chapters_root, "BACK", 540, func(): show_only(menu_root))

	howto_root = create_overlay_panel()
	ui.add_child(howto_root)
	howto_root.visible = false
	add_label(howto_root, "HOW TO PLAY", Vector2(470, 70), 46, Color(1, 0.82, 0.3))
	var howto_lines := [
		"WASD / arrows or left-side touch drag: move",
		"Shift: sprint  |  F/J: burst  |  Q: resonance pulse",
		"K: shield  |  L: dash  |  E: interact",
		"Space: jump  |  H: medkit  |  P / Esc: pause",
		"Collect shards, follow gold objectives, and defeat Sentinels.",
	]
	for i in range(howto_lines.size()):
		add_label(howto_root, howto_lines[i], Vector2(250, 160 + i * 58), 24, Color.WHITE)
	add_center_button(howto_root, "BACK", 520, func(): show_only(menu_root))

	credits_root = create_overlay_panel()
	ui.add_child(credits_root)
	credits_root.visible = false
	add_label(credits_root, "CREDITS", Vector2(520, 90), 46, Color(1, 0.82, 0.3))
	var credit_lines := [
		"SUPERCELL: Calder 2038",
		"GilesTech Studios",
		"Original rigged character and environment assets",
		"Godot 4  |  GDScript  |  Open-source production tools",
		"Original synthesized audio  |  Offline campaign",
	]
	for i in range(credit_lines.size()):
		add_label(credits_root, credit_lines[i], Vector2(320, 180 + i * 54), 24, Color.WHITE)
	add_center_button(credits_root, "BACK", 520, func(): show_only(menu_root))

	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.visible = false
	ui.add_child(hud)
	add_full_background(hud, Color(0, 0, 0, 0.0))
	var hud_panel := ColorRect.new()
	hud_panel.position = Vector2(18, 16)
	hud_panel.size = Vector2(330, 94)
	hud_panel.color = Color(0.02, 0.06, 0.11, 0.82)
	hud.add_child(hud_panel)
	add_label(hud, "EMERSON", Vector2(34, 28), 22, Color.WHITE)
	var hp_bg := ColorRect.new()
	hp_bg.position = Vector2(34, 54)
	hp_bg.size = Vector2(290, 16)
	hp_bg.color = Color(0.12, 0.14, 0.16)
	hp_bg.name = "HP_BG"
	hud.add_child(hp_bg)
	var hp_bar := ColorRect.new()
	hp_bar.position = Vector2(34, 54)
	hp_bar.size = Vector2(290, 16)
	hp_bar.color = Color(0.35, 0.95, 0.45)
	hp_bar.name = "HP"
	hud.add_child(hp_bar)
	var energy_bar := ColorRect.new()
	energy_bar.position = Vector2(34, 76)
	energy_bar.size = Vector2(290, 12)
	energy_bar.color = Color(0.25, 0.85, 1.0)
	energy_bar.name = "ENERGY"
	hud.add_child(energy_bar)
	add_label(hud, "SHARDS", Vector2(920, 28), 22, Color(1, 0.82, 0.35)).name = "SHARDS"
	add_action_button(hud, "BURST", Vector2(1160, 590), 54, do_burst)
	add_action_button(hud, "PULSE", Vector2(1042, 628), 44, do_pulse)
	add_action_button(hud, "SHIELD", Vector2(1160, 462), 42, do_shield)
	add_action_button(hud, "DASH", Vector2(1042, 500), 42, do_dash)
	add_action_button(hud, "USE", Vector2(928, 628), 38, do_interact)
	add_action_button(hud, "JUMP", Vector2(928, 520), 38, do_jump)
	add_action_button(hud, "II", Vector2(1218, 32), 28, _pause_game)

	dialogue_root = create_overlay_panel()
	ui.add_child(dialogue_root)
	dialogue_root.visible = false
	add_label(dialogue_root, "", Vector2(90, 520), 28, Color(0.45, 0.95, 1)).name = "SPEAKER"
	add_label(dialogue_root, "", Vector2(90, 566), 25, Color.WHITE).name = "DIALOGUE_TEXT"
	var dialogue_continue := Button.new()
	dialogue_continue.position = Vector2(1080, 640)
	dialogue_continue.size = Vector2(150, 44)
	dialogue_continue.text = "CONTINUE"
	dialogue_continue.pressed.connect(_advance_dialogue)
	dialogue_root.add_child(dialogue_continue)

	pause_root = create_overlay_panel()
	ui.add_child(pause_root)
	pause_root.visible = false
	add_label(pause_root, "PAUSED", Vector2(520, 160), 54, Color(1, 0.82, 0.3))
	add_center_button(pause_root, "RESUME", 250, _resume_game)
	add_center_button(pause_root, "SETTINGS", 318, _menu_settings)
	add_center_button(pause_root, "RESTART CHAPTER", 386, func(): start_chapter(chapter_idx))
	add_center_button(pause_root, "SAVE AND MENU", 454, _save_and_menu)

	complete_root = create_overlay_panel()
	ui.add_child(complete_root)
	complete_root.visible = false
	add_label(complete_root, "CHAPTER COMPLETE", Vector2(410, 180), 44, Color(1, 0.82, 0.3)).name = "COMPLETE_TITLE"
	add_center_button(complete_root, "NEXT CHAPTER", 300, _next_chapter)
	add_center_button(complete_root, "REPLAY CHAPTER", 368, func(): start_chapter(chapter_idx))
	add_center_button(complete_root, "MAIN MENU", 436, _save_and_menu)

	settings_root = create_overlay_panel()
	ui.add_child(settings_root)
	settings_root.visible = false
	add_label(settings_root, "SETTINGS", Vector2(500, 100), 48, Color(1, 0.82, 0.3))
	add_setting_row(settings_root, "Music", "MUSIC", 190)
	add_setting_row(settings_root, "Sound", "SFX", 250)
	add_setting_row(settings_root, "Graphics", "QUALITY", 310)
	add_setting_row(settings_root, "Subtitles", "SUBTITLES", 370)
	add_setting_row(settings_root, "Screen shake", "SHAKE", 430)
	add_center_button(settings_root, "BACK", 520, _settings_back)

	gameover_root = create_overlay_panel()
	ui.add_child(gameover_root)
	gameover_root.visible = false
	add_label(gameover_root, "SIGNAL LOST", Vector2(420, 180), 58, Color(1, 0.42, 0.38))
	add_center_button(gameover_root, "RESPAWN AT CHECKPOINT", 300, respawn_checkpoint)
	add_center_button(gameover_root, "RESTART CHAPTER", 368, func(): start_chapter(chapter_idx))
	add_center_button(gameover_root, "MAIN MENU", 436, _save_and_menu)

	choice_root = create_overlay_panel()
	ui.add_child(choice_root)
	choice_root.visible = false
	add_label(choice_root, "THE FINAL CHOICE", Vector2(390, 150), 46, Color(1, 0.82, 0.3))
	add_label(choice_root, "Broadcast Calder's memory or keep the archive locked?", Vector2(300, 220), 26, Color.WHITE)
	add_center_button(choice_root, "BROADCAST ARCHIVE", 330, func(): choose_ending(true))
	add_center_button(choice_root, "LOCK ARCHIVE", 398, func(): choose_ending(false))

	ending_root = create_overlay_panel()
	ui.add_child(ending_root)
	ending_root.visible = false
	add_label(ending_root, "SUPERCELL", Vector2(500, 160), 48, Color(1, 0.82, 0.3))
	add_label(ending_root, "", Vector2(300, 230), 26, Color.WHITE).name = "ENDING_TEXT"
	add_center_button(ending_root, "NEW GAME+", 390, start_new_game_plus)
	add_center_button(ending_root, "MAIN MENU", 458, _save_and_menu)

	show_only(menu_root)

func add_full_background(root: Control, color: Color = Color(0.018, 0.045, 0.09, 0.97)) -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = color
	root.add_child(bg)
	root.move_child(bg, 0)

func create_overlay_panel() -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.01, 0.04, 0.08, 0.92)
	root.add_child(bg)
	return root

func add_label(root: Control, text: String, pos: Vector2, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.size = Vector2(650, size + 20)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	root.add_child(label)
	return label

func add_menu_button(parent: Control, text: String, callback: Callable, enabled: bool = true) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(430, 48)
	button.text = text
	button.disabled = not enabled
	button.pressed.connect(callback)
	parent.add_child(button)

func add_center_button(root: Control, text: String, y: int, callback: Callable) -> void:
	var button := Button.new()
	button.position = Vector2(440, y)
	button.size = Vector2(400, 54)
	button.text = text
	button.pressed.connect(callback)
	root.add_child(button)

func add_action_button(root: Control, text: String, pos: Vector2, radius: float, callback: Callable) -> void:
	var button := Button.new()
	button.position = pos - Vector2(radius, radius)
	button.size = Vector2(radius * 2.0, radius * 2.0)
	button.text = text
	button.pressed.connect(callback)
	root.add_child(button)

func add_setting_row(root: Control, label_text: String, key: String, y: int) -> void:
	add_label(root, label_text, Vector2(300, y), 26, Color.WHITE)
	var minus := Button.new()
	minus.position = Vector2(760, y)
	minus.size = Vector2(64, 44)
	minus.text = "-"
	minus.pressed.connect(_setting_change.bind(key, -1))
	root.add_child(minus)
	var plus := Button.new()
	plus.position = Vector2(850, y)
	plus.size = Vector2(64, 44)
	plus.text = "+"
	plus.pressed.connect(_setting_change.bind(key, 1))
	root.add_child(plus)

func show_only(target: Control) -> void:
	for root in [splash_root, menu_root, chapters_root, howto_root, credits_root, hud, dialogue_root, pause_root, complete_root, settings_root, gameover_root, choice_root, ending_root]:
		if root != null:
			root.visible = root == target

func _menu_new_game() -> void:
	start_new_game()

func _menu_continue() -> void:
	var idx: int = clamp(int(save.get("chapter", 0)), 0, chapters.size() - 1)
	start_chapter(idx)

func _menu_chapters() -> void:
	show_only(chapters_root)
	for child in menu_root.get_children():
		pass

func _menu_settings() -> void:
	show_only(settings_root)

func _menu_howto() -> void:
	show_only(howto_root)

func _menu_credits() -> void:
	show_only(credits_root)

func _settings_back() -> void:
	persist_settings()
	if state == "pause":
		show_only(pause_root)
	else:
		show_only(menu_root)

func _setting_change(key: String, delta: int) -> void:
	match key:
		"MUSIC":
			settings["music"] = clamp(float(settings.get("music", 0.8)) + delta * 0.1, 0.0, 1.0)
		"SFX":
			settings["sfx"] = clamp(float(settings.get("sfx", 0.9)) + delta * 0.1, 0.0, 1.0)
		"QUALITY":
			settings["quality"] = clamp(int(settings.get("quality", 1)) + delta, 0, 2)
			# Graphics quality: Low, Medium, High
		"SUBTITLES":
			settings["subtitles"] = not bool(settings.get("subtitles", true))
		"SHAKE":
			settings["screen_shake"] = not bool(settings.get("screen_shake", true))
	persist_settings()

func _pause_game() -> void:
	if state == "play":
		state = "pause"
		show_only(pause_root)
		persist()

func _resume_game() -> void:
	state = "play"
	show_only(hud)

func _save_and_menu() -> void:
	persist()
	audio.stop_ambience()
	audio.play_music("menu_music")
	state = "menu"
	show_only(menu_root)

func _next_chapter() -> void:
	if chapter_idx < chapters.size() - 1:
		start_chapter(chapter_idx + 1)
	else:
		choice_root.visible = true
		show_only(choice_root)

func choose_ending(broadcast: bool) -> void:
	ending_text = "Calder recovered the memory and chose its future together." if broadcast else "Calder locked the archive and chose to rebuild in silence."
	save["ending"] = "broadcast" if broadcast else "lock"
	persist()
	var ending_label := ending_root.get_node("ENDING_TEXT")
	if ending_label is Label:
		ending_label.text = ending_text
	state = "ending"
	show_only(ending_root)

func start_new_game_plus() -> void:
	save["ng_plus"] = int(save.get("ng_plus", 0)) + 1
	save["completed"] = false
	persist()
	start_new_game()

func update_dialogue_ui() -> void:
	var speaker_node := dialogue_root.get_node("SPEAKER")
	var text_node := dialogue_root.get_node("DIALOGUE_TEXT")
	if speaker_node is Label:
		speaker_node.text = dialogue.speaker()
	if text_node is Label:
		text_node.text = dialogue.text()

func update_complete_ui() -> void:
	var title := complete_root.get_node("COMPLETE_TITLE")
	if title is Label:
		title.text = "CHAPTER COMPLETE"

func _advance_dialogue() -> void:
	if dialogue.advance():
		update_dialogue_ui()
	else:
		if dialogue_next == "play":
			state = "play"
			show_only(hud)
		elif dialogue_next == "complete":
			apply_rewards()
		elif dialogue_next == "choice":
			state = "choice"
			show_only(choice_root)

func update_hud() -> void:
	var hp_bar := hud.get_node_or_null("HP")
	var energy_bar := hud.get_node_or_null("ENERGY")
	var shards_label := hud.get_node_or_null("SHARDS")
	var max_hp := 100.0 + float(level - 1) * 12.0
	if hp_bar is ColorRect:
		hp_bar.size.x = 290.0 * clamp(player_hp / max_hp, 0.0, 1.0)
	if energy_bar is ColorRect:
		energy_bar.size.x = 290.0 * clamp(player_energy / 100.0, 0.0, 1.0)
	if shards_label is Label:
		shards_label.text = "SHARDS " + str(shards)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_P:
				_pause_game()
			KEY_ESCAPE:
				_pause_game()
			KEY_E:
				do_interact()
			KEY_Q:
				do_pulse()
			KEY_J, KEY_F:
				do_burst()
			KEY_K:
				do_shield()
			KEY_L:
				do_dash()
			KEY_H:
				if medkits > 0:
					medkits -= 1
					player_hp = min(player_hp + 45.0, 100.0 + float(level - 1) * 12.0)
					audio.sfx("pickup")
			KEY_SPACE:
				do_jump()
			KEY_ENTER:
				if state == "dialogue":
					_advance_dialogue()
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < 300.0 and event.position.y > 390.0:
			joy_active = true
			joy_origin = event.position
		elif joy_active:
			joy_active = false
			joy_vector = Vector2.ZERO
	elif event is InputEventScreenDrag and joy_active:
		var offset: Vector2 = event.position - joy_origin
		if offset.length() > 90.0:
			offset = offset.normalized() * 90.0
		joy_vector = offset / 90.0
