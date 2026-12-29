extends Node3D

const PLAYER_SPEED := 5.2
const SPRINT_SPEED := 8.0
const JUMP_VELOCITY := 5.0
const LOOK_SENSITIVITY := 0.006

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var move_touch := -1
var look_touch := -1
var move_vector := Vector2.ZERO
var jump_requested := false
var sprint_touch := false
var touch_start := Vector2.ZERO
var yaw := 0.0
var pitch := -0.16
var hud: CanvasLayer
var character_visual: Node3D

const EMERSON_SCENE: PackedScene = preload("res://Assets/ThirdParty/Characters/GameReady/Emerson.fbx")
const DIAMOND_SCENE: PackedScene = preload("res://Assets/ThirdParty/Characters/GameReady/Diamond.fbx")
var diamond_character: Node3D

func _ready() -> void:
	_build_city()
	_build_player()
	_build_diamond()
	_build_hud()

func _physics_process(delta: float) -> void:
	if not player:
		return
	var input_vector := move_vector
	if input_vector.length() < 0.05:
		input_vector = Vector2(
			float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
			float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
		).normalized()
	var basis := Basis(Vector3.UP, yaw)
	var direction := (basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var speed := SPRINT_SPEED if sprint_touch or Input.is_key_pressed(KEY_SHIFT) else PLAYER_SPEED
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 9.8 * delta
	elif jump_requested:
		player.velocity.y = JUMP_VELOCITY
	jump_requested = false
	if direction.length() > 0.08:
		player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
	player.move_and_slide()
	camera_pivot.rotation.y = yaw
	camera_pivot.rotation.x = pitch

func _input(event: InputEvent) -> void:
	var size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < size.x * 0.43 and event.position.y > size.y * 0.42 and move_touch == -1:
				move_touch = event.index
				touch_start = event.position
				move_vector = Vector2.ZERO
			elif event.position.x > size.x * 0.68 and event.position.y > size.y * 0.58:
				jump_requested = true
				sprint_touch = event.position.x < size.x * 0.84
			elif event.position.x > size.x * 0.43 and look_touch == -1:
				look_touch = event.index
				touch_start = event.position
		else:
			if event.index == move_touch:
				move_touch = -1
				move_vector = Vector2.ZERO
			if event.index == look_touch:
				look_touch = -1
			if event.position.x > size.x * 0.68:
				sprint_touch = false
	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			var offset: Vector2 = (event.position - touch_start) / Vector2(size.x, size.y)
			move_vector = Vector2(clampf(offset.x * 3.2, -1.0, 1.0), clampf(offset.y * 3.2, -1.0, 1.0))
		elif event.index == look_touch:
			yaw -= event.relative.x * LOOK_SENSITIVITY
			pitch = clampf(pitch - event.relative.y * LOOK_SENSITIVITY, -0.75, 0.22)
	elif event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE:
			get_tree().quit()
		if event.pressed and event.keycode == KEY_SPACE:
			jump_requested = true
		if event.keycode == KEY_SHIFT:
			sprint_touch = event.pressed

func _build_city() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.56, 0.68)
	env.ambient_light_energy = 0.7
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	_add_box("Street", Vector3(0, -0.18, 0), Vector3(42, 0.35, 70), Color(0.13, 0.16, 0.19), true)
	_add_box("Walkway_Left", Vector3(-8.2, 0.02, 0), Vector3(4.0, 0.4, 70), Color(0.31, 0.32, 0.30), true)
	_add_box("Walkway_Right", Vector3(8.2, 0.02, 0), Vector3(4.0, 0.4, 70), Color(0.31, 0.32, 0.30), true)
	for z in range(-30, 36, 8):
		_add_box("Road_Marking", Vector3(0, 0.012, z), Vector3(0.18, 0.025, 3.2), Color(0.83, 0.76, 0.48), false)
	var palette := [Color(0.19,0.25,0.29), Color(0.28,0.30,0.32), Color(0.36,0.29,0.23), Color(0.16,0.28,0.31)]
	for i in range(8):
		var z := -27.0 + float(i) * 8.0
		var h := 5.0 + float((i * 7) % 5)
		_add_building(Vector3(-13.0, h * 0.5, z), Vector3(7.0, h, 6.0), palette[i % palette.size()], i)
		_add_building(Vector3(13.0, h * 0.5, z + 3.0), Vector3(7.0, h + 2.0, 6.0), palette[(i + 2) % palette.size()], i + 1)
	_add_box("Calder_Plaza", Vector3(0, 0.02, -18), Vector3(9, 0.12, 8), Color(0.25,0.29,0.30), true)
	_add_box("Plaza_Sign", Vector3(-3.8, 2.0, -18), Vector3(0.16, 3.8, 0.16), Color(0.1,0.75,0.86), false)

func _add_building(pos: Vector3, dimensions: Vector3, tint: Color, seed: int) -> void:
	_add_box("Calder_Building", pos, dimensions, tint, true)
	for floor_index in range(maxi(1, int(dimensions.y / 2.2))):
		for side in [-1.0, 1.0]:
			var window_pos := pos + Vector3(side * (dimensions.x * 0.5 + 0.012), -dimensions.y * 0.5 + 1.4 + floor_index * 2.0, 0)
			_add_box("Window", window_pos, Vector3(0.04, 0.72, 1.05), Color(0.08,0.32,0.40) if seed % 2 == 0 else Color(0.11,0.20,0.27), false)

func _add_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color, solid: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.86
	mesh_instance.material_override = material
	mesh_instance.position = pos
	add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		body.position = pos
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
		add_child(body)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Emerson_Player"
	player.position = Vector3(0, 0.92, 7)
	add_child(player)
	character_visual = EMERSON_SCENE.instantiate() as Node3D
	character_visual.name = "Emerson_Imported_Character"
	player.add_child(character_visual)
	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.42
	capsule_shape.height = 1.8
	collision.shape = capsule_shape
	collision.position.y = 0.9
	player.add_child(collision)
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	player.add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 6.2
	arm.margin = 0.25
	camera_pivot.add_child(arm)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0, 0)
	camera.current = true
	arm.add_child(camera)

func _build_diamond() -> void:
	diamond_character = DIAMOND_SCENE.instantiate() as Node3D
	diamond_character.name = "Diamond_Story_Character"
	diamond_character.position = Vector3(3.2, 0.0, -1.5)
	add_child(diamond_character)
	var marker := OmniLight3D.new()
	marker.name = "Diamond_Signal_Marker"
	marker.position = Vector3(0.0, 2.2, 0.0)
	marker.light_color = Color(0.12, 0.78, 0.95)
	marker.light_energy = 0.65
	marker.omni_range = 4.0
	diamond_character.add_child(marker)
	var label := Label3D.new()
	label.name = "Character_Name"
	label.text = "DIAMOND"
	label.position = Vector3(0.0, 2.15, 0.0)
	label.font_size = 32
	label.modulate = Color(0.55, 0.9, 1.0)
	diamond_character.add_child(label)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var title := Label.new()
	title.text = "SUPERCELL  /  CALDER 2038"
	title.position = Vector2(28, 22)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.65, 0.92, 0.98))
	hud.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "CHAPTER 01  •  FIND DIAMOND"
	subtitle.position = Vector2(30, 52)
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.78, 0.84, 0.88))
	hud.add_child(subtitle)
	var controls := Label.new()
	controls.text = "LEFT: MOVE     RIGHT: LOOK     TAP LOWER-RIGHT: JUMP"
	controls.anchor_left = 0.0
	controls.anchor_top = 1.0
	controls.anchor_bottom = 1.0
	controls.position = Vector2(26, -42)
	controls.add_theme_font_size_override("font_size", 14)
	controls.add_theme_color_override("font_color", Color(0.88, 0.92, 0.94))
	hud.add_child(controls)
	var jump := Label.new()
	jump.text = "JUMP"
	jump.anchor_left = 1.0
	jump.anchor_top = 1.0
	jump.anchor_right = 1.0
	jump.anchor_bottom = 1.0
	jump.position = Vector2(-132, -116)
	jump.add_theme_font_size_override("font_size", 20)
	jump.add_theme_color_override("font_color", Color(0.45, 0.9, 0.98))
	hud.add_child(jump)
