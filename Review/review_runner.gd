extends Node3D

const OUT := "res://Review/Output/"
const MEN := "res://Review/Assets/Characters/Men/"
const WOMEN := "res://Review/Assets/Characters/Women/"
const DT := "res://Review/Assets/Downtown/"
const CARS := "res://Review/Assets/Cars/"
const NATURE := "res://Review/Assets/Nature/"

var camera: Camera3D
var world: WorldEnvironment
var stage_floor: MeshInstance3D
var frame_index := 0
var emerson: Node3D
var emerson_player: AnimationPlayer
var emerson_skeleton: Skeleton3D

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_setup_lighting()
	await get_tree().process_frame
	await _capture_cast()
	await _capture_recolors()
	await _capture_skin_range()
	await _capture_antagonist()
	await _capture_city()
	await _capture_animation()
	print("SUPERCELL Godot review evidence complete.")
	get_tree().quit()

func _setup_lighting() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.66, 0.73, 0.82)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 38.0
	add_child(camera)
	stage_floor = MeshInstance3D.new()
	var floor := stage_floor
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 80)
	floor.mesh = plane
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.12, 0.15, 0.18)
	floor_mat.roughness = 0.92
	floor.material_override = floor_mat
	floor.position.y = -0.04
	add_child(floor)

func _load_model(path: String) -> Node3D:
	if not ResourceLoader.exists(path):
		push_warning("Missing review model: " + path)
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		push_warning("Could not import review model: " + path)
		return null
	var node := packed.instantiate() as Node3D
	if node == null:
		push_warning("Review model root is not Node3D: " + path)
		return null
	add_child(node)
	return node

func _mesh_bounds(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			var b := mi.global_transform * mi.get_aabb()
			result = b if first else result.merge(b)
			first = false
		for child in n.get_children():
			stack.append(child)
	return result

func _fit(root: Node3D, target_height: float) -> AABB:
	var b := _mesh_bounds(root)
	if b.size.y <= 0.001:
		return b
	root.scale *= target_height / b.size.y
	b = _mesh_bounds(root)
	var anchor := root.global_position
	root.global_position += Vector3(anchor.x - b.get_center().x, anchor.y - b.position.y, anchor.z - b.get_center().z)
	return _mesh_bounds(root)

func _label(text_value: String, pos: Vector3, font_size := 64) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.font_size = font_size
	label.pixel_size = 0.004
	label.modulate = Color(0.92, 0.97, 1.0)
	label.outline_size = 8
	label.outline_modulate = Color(0.02, 0.04, 0.07)
	label.position = pos
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func _clear_review_nodes() -> void:
	for child in get_children():
		if child != world and child != camera and child != stage_floor:
			child.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

func _aim(pos: Vector3, target: Vector3, lens := 38.0) -> void:
	camera.fov = lens
	camera.global_position = pos
	camera.look_at(target, Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame

func _capture(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path(OUT + name)
	var err := img.save_png(path)
	if err != OK:
		push_error("Could not save evidence image: " + path)
	else:
		print("EVIDENCE " + path + " " + str(img.get_width()) + "x" + str(img.get_height()))

func _capture_cast() -> void:
	var paths := [
		["Emerson candidate", MEN + "Casual_Hoodie.gltf"],
		["Tony candidate", MEN + "Casual_2.gltf"],
		["Patrick candidate", MEN + "Suit.gltf"],
		["Hubert candidate", MEN + "Worker.gltf"],
		["Harrison candidate", MEN + "Beach.gltf"],
		["Diamond candidate", WOMEN + "Casual.gltf"],
		["Lawrencia candidate", WOMEN + "Formal.gltf"],
		["Mary-Ann candidate", WOMEN + "Worker.gltf"],
		["Patrice candidate", WOMEN + "Punk.gltf"],
		["Alternate formal", WOMEN + "Suit.gltf"]
	]
	for i in range(paths.size()):
		var item: Array = paths[i]
		var model := _load_model(item[1])
		if model == null:
			continue
		var x := (i - 4.5) * 1.45
		model.position = Vector3(x, 0, 0)
		_fit(model, 1.75)
		_label(item[0], Vector3(x, 1.95, 0), 34)
	await _aim(Vector3(0, 2.3, 18.5), Vector3(0, 1.0, 0), 43)
	await _capture("cast-front.png")
	await _clear_review_nodes()

func _find_skeleton(root: Node) -> Skeleton3D:
	if root is Skeleton3D:
		return root as Skeleton3D
	for child in root.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _tint(root: Node3D, skin: Color, cloth: Color) -> void:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.mesh:
				for s in range(mi.mesh.get_surface_count()):
					var source := mi.get_active_material(s)
					if source == null:
						continue
					var mat := source.duplicate() as StandardMaterial3D
					if mat == null:
						continue
					var key := (source.resource_name + " " + str(s)).to_lower()
					if "skin" in key:
						mat.albedo_color = skin
						mi.set_surface_override_material(s, mat)
					elif "purple" in key or "lightblue" in key or "white" in key or "grey" in key or "orange" in key or "brown" in key:
						mat.albedo_color = cloth
						mi.set_surface_override_material(s, mat)
		for child in n.get_children():
			stack.append(child)

func _capture_recolors() -> void:
	emerson = _load_model(MEN + "Casual_Hoodie.gltf")
	var diamond := _load_model(WOMEN + "Casual.gltf")
	if emerson:
		emerson.position = Vector3(-1.0, 0, 0)
		_fit(emerson, 1.78)
		_tint(emerson, Color8(111, 67, 42), Color8(0, 174, 205))
		_label("EMERSON · CYAN", Vector3(-1.0, 2.05, 0), 42)
	if diamond:
		diamond.position = Vector3(1.0, 0, 0)
		_fit(diamond, 1.72)
		_tint(diamond, Color8(133, 82, 53), Color8(0, 133, 145))
		_label("DIAMOND · TEAL", Vector3(1.0, 2.0, 0), 42)
	await _aim(Vector3(0, 1.7, 7.5), Vector3(0, 1.0, 0), 42)
	await _capture("recolor-closeup.png")
	await _clear_review_nodes()

func _capture_skin_range() -> void:
	var tones := [
		["Tone A", Color8(83, 48, 31)],
		["Tone B", Color8(111, 67, 42)],
		["Tone C", Color8(145, 91, 59)],
		["Tone D", Color8(181, 125, 84)]
	]
	for i in range(tones.size()):
		var model := _load_model(MEN + "Casual_Hoodie.gltf")
		if model == null:
			continue
		var x := (i - 1.5) * 1.55
		model.position = Vector3(x, 0, 0)
		_fit(model, 1.75)
		_tint(model, tones[i][1], Color8(0, 174, 205))
		_label(tones[i][0], Vector3(x, 1.98, 0), 42)
	await _aim(Vector3(0, 2.2, 9.5), Vector3(0, 1.0, 0), 42)
	await _capture("skin-tone-range.png")
	await _clear_review_nodes()

func _capture_antagonist() -> void:
	var candidates := [
		["EMERSON · HOODIE", MEN + "Casual_Hoodie.gltf", Color8(0, 174, 205)],
		["PATRICK · SUIT", MEN + "Suit.gltf", Color8(80, 100, 122)],
		["ANTAGONIST · WORKER", MEN + "Worker.gltf", Color8(91, 27, 43)]
	]
	for i in range(candidates.size()):
		var item: Array = candidates[i]
		var model := _load_model(item[1])
		if model == null:
			continue
		var x := (i - 1) * 2.0
		model.position = Vector3(x, 0, 0)
		_fit(model, 1.78)
		_tint(model, Color8(111, 67, 42), item[2])
		_label(item[0], Vector3(x, 2.05, 0), 38)
	await _aim(Vector3(0, 2.2, 9.0), Vector3(0, 1.0, 0), 42)
	await _capture("antagonist-comparison.png")
	await _clear_review_nodes()

func _city_instance(path: String, pos: Vector3, height: float, rotation_y := 0.0) -> Node3D:
	var node := _load_model(path)
	if node:
		node.position = pos
		node.rotation.y = rotation_y
		_fit(node, height)
	return node

func _capture_city() -> void:
	var street := _load_model(DT + "Street_4WayIntersection.gltf")
	if street:
		street.position = Vector3.ZERO
	_city_instance(DT + "Building_Large_2.gltf", Vector3(-11, 0, -5), 10.0)
	_city_instance(DT + "Building_Medium_2_001.gltf", Vector3(10, 0, -7), 7.0)
	_city_instance(DT + "Building_Small_1.gltf", Vector3(11, 0, 9), 4.5)
	_city_instance(CARS + "sedan.glb", Vector3(-3.5, 0, 1.0), 1.55, PI * 0.5)
	_city_instance(CARS + "suv.glb", Vector3(3.5, 0, -1.2), 1.75, -PI * 0.5)
	_city_instance(CARS + "taxi.glb", Vector3(0, 0, 5.5), 1.55, PI)
	_city_instance(NATURE + "CommonTree_1.fbx", Vector3(-7.5, 0, 6.0), 5.2)
	_city_instance(NATURE + "CommonTree_3.fbx", Vector3(8.0, 0, 5.0), 4.7)
	_city_instance(NATURE + "Bush_Common.fbx", Vector3(-4.8, 0, -3.0), 1.1)
	_city_instance(NATURE + "Bush_Common_Flowers.fbx", Vector3(5.0, 0, -3.5), 1.2)
	_city_instance(NATURE + "Plant_7_Big.fbx", Vector3(-5.0, 0, 3.0), 1.0)
	_city_instance(NATURE + "Fern_1.fbx", Vector3(5.0, 0, 3.0), 0.9)
	_label("CALDER · DAYLIGHT ASSET COMPATIBILITY", Vector3(0, 11.0, -1.0), 52)
	await _aim(Vector3(20, 15, 25), Vector3(0, 2.0, 0), 52)
	await _capture("city-street-daylight.png")
	await _clear_review_nodes()

func _make_procedural_clip(player: AnimationPlayer, skeleton: Skeleton3D, clip_name: String, kind: String) -> void:
	var lib: AnimationLibrary
	if player.has_animation_library(&""):
		lib = player.get_animation_library(&"")
	else:
		lib = AnimationLibrary.new()
		player.add_animation_library(&"", lib)
	if lib.has_animation(clip_name):
		return
	var anim := Animation.new()
	anim.resource_name = clip_name
	var duration := 0.9
	if kind == "Jump": duration = 0.55
	if kind == "Fall": duration = 0.75
	if kind == "Land": duration = 0.42
	if kind == "Talk": duration = 1.2
	if kind == "Celebrate": duration = 1.0
	anim.length = duration
	anim.loop_mode = Animation.LOOP_LINEAR if kind in ["Sprint", "Fall", "Talk"] else Animation.LOOP_NONE
	var names := ["Hips", "Chest", "UpperArm.L", "UpperArm.R", "LowerArm.L", "LowerArm.R", "UpperLeg.L", "UpperLeg.R", "LowerLeg.L", "LowerLeg.R", "Head"]
	var phases := [0.0, 0.25, 0.5, 0.75, 1.0]
	for bone_name in names:
		var idx := skeleton.find_bone(bone_name)
		if idx < 0:
			continue
		var track := anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(track, NodePath("%s:bone_pose/%d/rotation" % [str(player.get_path_to(skeleton)), idx]))
		anim.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
		var base := skeleton.get_bone_pose_rotation(idx)
		for phase in phases:
			var angle := 0.0
			var side := -1.0 if bone_name.ends_with(".L") else 1.0
			var wave := sin(phase * TAU)
			match kind:
				"Sprint":
					if "UpperLeg" in bone_name: angle = wave * 0.82 * side
					elif "UpperArm" in bone_name: angle = -wave * 0.62 * side
					elif "LowerArm" in bone_name: angle = -0.28
				"Jump":
					if "UpperLeg" in bone_name: angle = -sin(phase * PI) * 0.30
					elif "UpperArm" in bone_name: angle = sin(phase * PI) * 0.62
					elif bone_name == "Chest": angle = -sin(phase * PI) * 0.10
				"Fall":
					if "UpperArm" in bone_name: angle = side * 0.18
					elif "UpperLeg" in bone_name: angle = -0.12
					elif bone_name == "Chest": angle = 0.08
				"Land":
					if "UpperLeg" in bone_name: angle = -sin(phase * PI) * 0.34
					elif "LowerLeg" in bone_name: angle = sin(phase * PI) * 0.42
					elif bone_name == "Chest": angle = -sin(phase * PI) * 0.08
				"Talk":
					if "UpperArm.R" == bone_name: angle = 0.25 + wave * 0.13
					elif "LowerArm.R" == bone_name: angle = -0.35
					elif bone_name == "Head": angle = sin(phase * TAU) * 0.035
				"Celebrate":
					if "UpperArm" in bone_name: angle = -0.95 + sin(phase * TAU) * 0.08
					elif "LowerArm" in bone_name: angle = -0.20
					elif bone_name == "Chest": angle = -0.10
			var axis := Vector3.RIGHT
			var rot := base * Quaternion(axis, angle)
			anim.track_insert_key(track, duration * phase, rot)
	lib.add_animation(clip_name, anim)

func _capture_animation() -> void:
	emerson = _load_model(MEN + "Casual_Hoodie.gltf")
	if emerson == null:
		push_error("Emerson candidate failed to load for animation evidence.")
		return
	emerson.position = Vector3.ZERO
	_fit(emerson, 1.78)
	emerson_player = emerson.find_child("AnimationPlayer", true, false) as AnimationPlayer
	emerson_skeleton = _find_skeleton(emerson)
	if emerson_player == null or emerson_skeleton == null:
		push_error("Emerson candidate has no usable AnimationPlayer/Skeleton3D.")
		return
	_make_procedural_clip(emerson_player, emerson_skeleton, "Review_Sprint", "Sprint")
	_make_procedural_clip(emerson_player, emerson_skeleton, "Review_Jump", "Jump")
	_make_procedural_clip(emerson_player, emerson_skeleton, "Review_Fall", "Fall")
	_make_procedural_clip(emerson_player, emerson_skeleton, "Review_Land", "Land")
	_make_procedural_clip(emerson_player, emerson_skeleton, "Review_Talk", "Talk")
	_make_procedural_clip(emerson_player, emerson_skeleton, "Review_Celebrate", "Celebrate")
	var sequence := [
		["Idle", "Idle"],
		["Walk", "Walk"],
		["Run", "Run"],
		["Sprint", "Review_Sprint"],
		["Jump", "Review_Jump"],
		["Fall", "Review_Fall"],
		["Land", "Review_Land"],
		["Talk", "Review_Talk"],
		["Celebrate", "Review_Celebrate"]
	]
	await _aim(Vector3(0, 1.65, 5.5), Vector3(0, 0.95, 0), 43)
	var index := 0
	for entry in sequence:
		var clip := String(entry[1])
		if emerson_player.has_animation(clip):
			emerson_player.play(clip)
			emerson_player.seek(0.0, true)
		else:
			push_warning("Animation preview clip missing: " + clip)
		for tick in range(7):
			await get_tree().process_frame
			var image := get_viewport().get_texture().get_image()
			image.save_png(ProjectSettings.globalize_path(OUT + "anim-%03d.png" % index))
			index += 1
			await get_tree().create_timer(0.075).timeout
