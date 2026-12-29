extends Node3D

const MEN := ["Beach.gltf", "Casual_2.gltf", "Casual_Hoodie.gltf", "Suit.gltf", "Worker.gltf"]
const WOMEN := ["Casual.gltf", "Formal.gltf", "Punk.gltf", "Suit.gltf", "Worker.gltf"]
const MEN_DIR := "res://Review/assets/characters/men/"
const WOMEN_DIR := "res://Review/assets/characters/women/"
const DT := "res://Review/assets/downtown/"
const NATURE := "res://Review/assets/nature/"
const CARS := "res://Review/assets/cars/"
var evidence_dir := "res://Review/evidence"

func _ready() -> void:
    _setup_world()
    await get_tree().process_frame
    _render_cast_lineup()
    await _capture("01-cast-lineup.png")
    _clear_stage()
    _render_pair()
    await _capture("02-emerson-diamond.png")
    _clear_stage()
    _render_skin_range()
    await _capture("03-skin-tone-range.png")
    _clear_stage()
    _render_antagonist_group()
    await _capture("04-antagonist-comparison.png")
    _clear_stage()
    _render_city()
    await _capture("05-calder-daylight-city.png")
    get_tree().quit()

func _setup_world() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.22, 0.47, 0.75)
    sky_mat.sky_horizon_color = Color(0.82, 0.76, 0.64)
    sky_mat.ground_bottom_color = Color(0.20, 0.22, 0.24)
    sky_mat.ground_horizon_color = Color(0.58, 0.54, 0.48)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.75, 0.80)
    env.ambient_light_energy = 0.85
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = env
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

func _camera(pos: Vector3, target: Vector3, fov := 48.0) -> void:
    var old := get_node_or_null("ReviewCamera")
    if old: old.queue_free()
    var camera := Camera3D.new()
    camera.name = "ReviewCamera"
    camera.position = pos
    camera.fov = fov
    add_child(camera)
    camera.look_at(target, Vector3.UP)
    camera.current = true

func _floor(size := Vector2(24, 18), color := Color(0.48, 0.43, 0.36)) -> void:
    var ground := MeshInstance3D.new()
    var mesh := PlaneMesh.new()
    mesh.size = size
    ground.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.92
    ground.material_override = mat
    ground.position.y = -0.06
    add_child(ground)

func _model(path: String, pos: Vector3, scale_value := 1.0, yaw := 0.0) -> Node3D:
    if not ResourceLoader.exists(path):
        push_warning("Missing review model: " + path)
        return Node3D.new()
    var packed := load(path) as PackedScene
    if packed == null:
        push_warning("Could not load review model: " + path)
        return Node3D.new()
    var actor := packed.instantiate() as Node3D
    add_child(actor)
    actor.position = pos
    actor.scale = Vector3.ONE * scale_value
    actor.rotation.y = deg_to_rad(yaw)
    return actor

func _character(path: String, pos: Vector3, skin: Color, outfit: Color, hair: Color, scale_value := 1.0) -> Node3D:
    var actor := _model(path, pos, scale_value)
    _recolor(actor, skin, outfit, hair)
    return actor

func _recolor(root: Node, skin: Color, outfit: Color, hair: Color) -> void:
    for child in root.get_children():
        if child is MeshInstance3D:
            var mi := child as MeshInstance3D
            if mi.mesh:
                for surface in range(mi.mesh.get_surface_count()):
                    var source := mi.get_active_material(surface)
                    if source == null: continue
                    var mat := source.duplicate() as StandardMaterial3D
                    if mat == null: continue
                    var key: String = mi.mesh.surface_get_name(surface).to_lower() + " " + source.resource_name.to_lower()
                    if key.contains("skin"):
                        mat.albedo_color = skin
                        mi.set_surface_override_material(surface, mat)
                    elif key.contains("hair") or key.contains("brow"):
                        mat.albedo_color = hair
                        mi.set_surface_override_material(surface, mat)
                    elif key.contains("purple") or key.contains("white") or key.contains("grey") or key.contains("orange") or key.contains("brown") or key.contains("lightblue"):
                        mat.albedo_color = outfit
                        mi.set_surface_override_material(surface, mat)
        _recolor(child, skin, outfit, hair)

func _label(parent: Node3D, text_value: String, y := 2.15) -> void:
    var label := Label3D.new()
    label.text = text_value
    label.font_size = 48
    label.pixel_size = 0.008
    label.position = Vector3(0, y, 0)
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.modulate = Color(0.96, 0.98, 1.0)
    parent.add_child(label)

func _render_cast_lineup() -> void:
    _floor(Vector2(30, 22), Color(0.54, 0.48, 0.39))
    var names := ["Emerson", "Tony", "Patrick", "Hubert", "Harrison", "Diamond", "Lawrencia", "Mary-Ann", "Patrice", "Antagonist"]
    for i in range(10):
        var path: String = MEN_DIR + MEN[i] if i < 5 else WOMEN_DIR + WOMEN[i - 5]
        var skin := Color(0.34 + float(i % 4) * 0.075, 0.19 + float(i % 4) * 0.045, 0.12 + float(i % 4) * 0.025)
        var outfit := Color(0.02, 0.55, 0.62) if i % 2 == 0 else Color(0.05, 0.31, 0.38)
        var row := 0.0 if i < 5 else -3.2
        var col := i if i < 5 else i - 5
        var actor := _character(path, Vector3((float(col) - 2.0) * 2.25, 0, row), skin, outfit, Color(0.055, 0.025, 0.018), 1.05)
        _label(actor, names[i], 2.05)
    _camera(Vector3(0, 4.2, 13.8), Vector3(0, 1.0, -1.4), 48)

func _render_pair() -> void:
    _floor(Vector2(12, 10))
    var em := _character(MEN_DIR + "Casual_Hoodie.gltf", Vector3(-1.05, 0, 0), Color(0.30, 0.17, 0.11), Color(0.01, 0.62, 0.72), Color(0.035, 0.018, 0.012), 1.12)
    var di := _character(WOMEN_DIR + "Casual.gltf", Vector3(1.05, 0, 0), Color(0.43, 0.27, 0.18), Color(0.02, 0.48, 0.43), Color(0.045, 0.022, 0.014), 1.12)
    _label(em, "EMERSON", 2.08)
    _label(di, "DIAMOND", 2.08)
    _camera(Vector3(0, 2.4, 7.1), Vector3(0, 1.0, 0), 42)

func _render_skin_range() -> void:
    _floor(Vector2(12, 10))
    var tones := [Color(0.25,0.13,0.08), Color(0.36,0.21,0.13), Color(0.49,0.31,0.20), Color(0.62,0.42,0.29)]
    var names := ["Tone A", "Tone B", "Tone C", "Tone D"]
    for i in range(4):
        var actor := _character(MEN_DIR + "Casual_Hoodie.gltf", Vector3((i - 1.5) * 1.65, 0, 0), tones[i], Color(0.02, 0.56, 0.68), Color(0.035, 0.018, 0.012), 0.92)
        _label(actor, names[i], 2.05)
    _camera(Vector3(0, 2.55, 8.2), Vector3(0, 1.0, 0), 46)

func _render_antagonist_group() -> void:
    _floor(Vector2(12, 10), Color(0.30, 0.31, 0.33))
    var em := _character(MEN_DIR + "Casual_Hoodie.gltf", Vector3(-2.0, 0, 0), Color(0.30,0.17,0.11), Color(0.01,0.62,0.72), Color(0.035,0.018,0.012), 1.0)
    var pat := _character(MEN_DIR + "Suit.gltf", Vector3(0, 0, 0), Color(0.42,0.25,0.16), Color(0.12,0.15,0.19), Color(0.035,0.018,0.012), 1.0)
    var ant := _character(MEN_DIR + "Casual_2.gltf", Vector3(2.0, 0, 0), Color(0.25,0.13,0.08), Color(0.12,0.10,0.12), Color(0.012,0.008,0.006), 1.0)
    _label(em, "EMERSON", 2.05)
    _label(pat, "PATRICK", 2.05)
    _label(ant, "ANTAGONIST", 2.05)
    _camera(Vector3(0, 2.6, 9.2), Vector3(0, 1.0, 0), 47)

func _render_city() -> void:
    _floor(Vector2(60, 48), Color(0.39,0.38,0.34))
    _model(DT + "Street_2Lane.gltf", Vector3(0, 0.0, 0), 1.5)
    _model(DT + "Sidewalk_Straight_3m.gltf", Vector3(-5.0, 0.02, 0), 1.5)
    _model(DT + "Sidewalk_Straight_3m.gltf", Vector3(5.0, 0.02, 0), 1.5)
    _model(DT + "Building_Large_2.gltf", Vector3(-9.0, 0, -8), 1.1, 12)
    _model(DT + "Building_Medium_2_001.gltf", Vector3(8.0, 0, -9), 1.0, -10)
    _model(DT + "Building_Small_1.gltf", Vector3(-9.0, 0, 3), 1.0, 8)
    _model(DT + "Building_Medium_2_001.gltf", Vector3(9.0, 0, 3), 0.9, -8)
    _model(CARS + "sedan.glb", Vector3(-2.0, 0.1, -2.0), 1.2, 90)
    _model(CARS + "suv.glb", Vector3(2.5, 0.1, -7.0), 1.2, 90)
    _model(CARS + "taxi.glb", Vector3(2.0, 0.1, 2.5), 1.2, -90)
    _model(NATURE + "CommonTree_1.gltf", Vector3(-6.0, 0, -3), 1.5)
    _model(NATURE + "CommonTree_3.gltf", Vector3(6.0, 0, -4), 1.4)
    _model(NATURE + "Pine_5.gltf", Vector3(-6.0, 0, 6), 1.25)
    _model(DT + "Prop_Planter_Single.gltf", Vector3(4.8, 0, 4.0), 1.0)
    _model(NATURE + "Bush_Common_Flowers.gltf", Vector3(4.8, 0.25, 4.0), 0.65)
    var em := _character(MEN_DIR + "Casual_Hoodie.gltf", Vector3(-0.8, 0.0, 5.0), Color(0.30,0.17,0.11), Color(0.01,0.62,0.72), Color(0.035,0.018,0.012), 1.0)
    var di := _character(WOMEN_DIR + "Casual.gltf", Vector3(0.8, 0.0, 5.2), Color(0.43,0.27,0.18), Color(0.02,0.48,0.43), Color(0.045,0.022,0.014), 1.0)
    _label(em, "EMERSON", 2.0)
    _label(di, "DIAMOND", 2.0)
    _camera(Vector3(0, 5.0, 13.0), Vector3(0, 1.1, -1.5), 62)

func _clear_stage() -> void:
    for child in get_children():
        if child is not WorldEnvironment and child is not DirectionalLight3D:
            child.queue_free()
    await get_tree().process_frame

func _capture(file_name: String) -> void:
    await get_tree().process_frame
    await get_tree().process_frame
    var image := get_viewport().get_texture().get_image()
    var folder := ProjectSettings.globalize_path(evidence_dir)
    DirAccess.make_dir_recursive_absolute(folder)
    image.save_png(folder.path_join(file_name))
