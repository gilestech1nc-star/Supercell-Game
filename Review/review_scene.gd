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
    _render_hair_variation()
    await _capture("03-hair-variation.png")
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
    sky_mat.sky_top_color = Color(0.16, 0.39, 0.68)
    sky_mat.sky_horizon_color = Color(0.62, 0.72, 0.80)
    sky_mat.ground_bottom_color = Color(0.18, 0.20, 0.21)
    sky_mat.ground_horizon_color = Color(0.43, 0.44, 0.43)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.68, 0.72, 0.78)
    env.ambient_light_energy = 0.55
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure = 0.82
    world.environment = env
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -28, 0)
    sun.light_energy = 0.82
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 65.0
    add_child(sun)

func _camera(pos: Vector3, target: Vector3, fov := 48.0) -> void:
    var old := get_node_or_null("ReviewCamera")
    if old: old.queue_free()
    var camera := Camera3D.new()
    camera.name = "ReviewCamera"
    camera.position = pos
    camera.fov = fov
    camera.near = 0.05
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

func _box(name: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var item := MeshInstance3D.new()
    item.name = name
    var mesh := BoxMesh.new()
    mesh.size = size
    item.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.88
    item.material_override = mat
    item.position = pos
    add_child(item)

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

func _character(path: String, pos: Vector3, skin: Color, outfit: Color, hair: Color, scale_value := 1.0, yaw := 0.0) -> Node3D:
    var actor := _model(path, pos, scale_value, yaw)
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

func _label_at(text_value: String, pos: Vector3, color := Color(0.96, 0.98, 1.0), font_size := 44) -> void:
    var label := Label3D.new()
    label.text = text_value
    label.font_size = font_size
    label.pixel_size = 0.009
    label.position = pos
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.modulate = color
    label.outline_size = 8
    label.outline_modulate = Color(0.06, 0.08, 0.10, 0.95)
    add_child(label)

func _render_cast_lineup() -> void:
    _floor(Vector2(30, 22), Color(0.52, 0.45, 0.36))
    _box("warm_backdrop", Vector3(0, 5.0, -5.8), Vector3(30, 10, 0.25), Color(0.46, 0.34, 0.25))
    var names := ["Emerson", "Tony", "Patrick", "Hubert", "Harrison", "Diamond", "Lawrencia", "Mary-Ann", "Patrice", "Antagonist"]
    for i in range(10):
        var female := i >= 5
        var path: String = (WOMEN_DIR + WOMEN[i - 5]) if female else (MEN_DIR + MEN[i])
        var col := i if i < 5 else i - 5
        var zrow := 1.9 if i < 5 else -2.0
        var x := (float(col) - 2.0) * 2.55
        var skin := Color(0.30 + float(i % 4) * 0.085, 0.17 + float(i % 4) * 0.052, 0.11 + float(i % 4) * 0.032)
        var outfit := Color(0.02, 0.55, 0.62) if i % 2 == 0 else Color(0.08, 0.30, 0.38)
        var hair := Color(0.035, 0.018, 0.012) if i % 2 == 0 else Color(0.10, 0.045, 0.022)
        _character(path, Vector3(x, 0, zrow), skin, outfit, hair, 1.42)
        _label_at(names[i], Vector3(x, 2.55, zrow + 0.25), Color(1, 0.98, 0.92), 38)
    _camera(Vector3(0, 6.3, 18.5), Vector3(0, 1.0, 0), 54)

func _render_pair() -> void:
    _floor(Vector2(14, 12), Color(0.43, 0.38, 0.32))
    _box("warm_wall", Vector3(0, 3.4, -3.4), Vector3(14, 7, 0.3), Color(0.48, 0.36, 0.28))
    var em := _character(MEN_DIR + "Casual_Hoodie.gltf", Vector3(-0.92, 0, 0), Color(0.30, 0.17, 0.11), Color(0.01, 0.62, 0.72), Color(0.035, 0.018, 0.012), 1.32)
    var di := _character(WOMEN_DIR + "Formal.gltf", Vector3(0.92, 0, 0), Color(0.43, 0.27, 0.18), Color(0.02, 0.48, 0.43), Color(0.10, 0.045, 0.022), 1.32)
    _label_at("EMERSON", Vector3(-1.0, 2.75, 0.15), Color(0.98, 1, 1), 42)
    _label_at("DIAMOND", Vector3(0.85, 2.75, 0.15), Color(0.98, 1, 1), 42)
    _camera(Vector3(0, 2.45, 5.3), Vector3(0, 1.48, 0), 37)

func _render_hair_variation() -> void:
    _floor(Vector2(15, 11), Color(0.42, 0.39, 0.35))
    _box("hair_board_backdrop", Vector3(0, 3.5, -3.2), Vector3(15, 7, 0.25), Color(0.23, 0.29, 0.33))
    var paths := [MEN_DIR + "Casual_Hoodie.gltf", WOMEN_DIR + "Casual.gltf", WOMEN_DIR + "Punk.gltf", MEN_DIR + "Suit.gltf"]
    var names := ["EMERSON • BLACK", "DIAMOND • DARK BROWN", "LAWR E N C I A • BLACK", "PATRICK • DARK BROWN"]
    var tones := [Color(0.30,0.17,0.11), Color(0.43,0.27,0.18), Color(0.36,0.21,0.13), Color(0.49,0.31,0.20)]
    var hairs := [Color(0.012,0.008,0.006), Color(0.12,0.055,0.026), Color(0.018,0.012,0.009), Color(0.085,0.038,0.018)]
    var outfits := [Color(0.01,0.62,0.72), Color(0.02,0.48,0.43), Color(0.24,0.18,0.34), Color(0.12,0.15,0.19)]
    for i in range(4):
        var x := (float(i) - 1.5) * 2.8
        _character(paths[i], Vector3(x, 0, 0), tones[i], outfits[i], hairs[i], 1.22)
        _label_at(names[i], Vector3(x, 2.55, 0.1), Color(1, 0.98, 0.91), 30)
    _camera(Vector3(0, 3.0, 9.4), Vector3(0, 1.2, 0), 49)

func _render_antagonist_group() -> void:
    _floor(Vector2(14, 11), Color(0.30, 0.31, 0.33))
    _box("dark_comparison_backdrop", Vector3(0, 3.5, -3.2), Vector3(14, 7, 0.25), Color(0.16, 0.19, 0.23))
    var xs := [-3.4, 0.0, 3.4]
    _character(MEN_DIR + "Casual_Hoodie.gltf", Vector3(xs[0], 0, 0), Color(0.30,0.17,0.11), Color(0.01,0.62,0.72), Color(0.035,0.018,0.012), 1.28)
    _character(MEN_DIR + "Suit.gltf", Vector3(xs[1], 0, 0), Color(0.42,0.25,0.16), Color(0.12,0.15,0.19), Color(0.10,0.045,0.022), 1.28)
    _character(MEN_DIR + "Worker.gltf", Vector3(xs[2], 0, 0), Color(0.25,0.13,0.08), Color(0.13,0.10,0.12), Color(0.012,0.008,0.006), 1.40)
    _label_at("EMERSON", Vector3(xs[0] - 0.7, 2.7, 0.1), Color(0.98,1,1), 42)
    _label_at("PATRICK", Vector3(xs[1] - 0.7, 2.7, 0.1), Color(0.98,1,1), 42)
    _label_at("ANTAGONIST", Vector3(xs[2] - 1.0, 2.9, 0.1), Color(1,0.76,0.70), 38)
    _camera(Vector3(0, 3.2, 11.5), Vector3(0, 1.25, 0), 48)

func _render_city() -> void:
    _floor(Vector2(60, 48), Color(0.32,0.34,0.35))
    _model(DT + "Street_2Lane.gltf", Vector3(0, 0.0, 0), 1.5)
    _model(DT + "Sidewalk_Straight_3m.gltf", Vector3(-5.0, 0.02, 0), 1.5)
    _model(DT + "Sidewalk_Straight_3m.gltf", Vector3(5.0, 0.02, 0), 1.5)
    _model(DT + "Building_Large_2.gltf", Vector3(-9.0, 0, -8), 1.1, 12)
    _model(DT + "Building_Medium_2_001.gltf", Vector3(8.0, 0, -9), 1.0, -10)
    _model(DT + "Building_Small_1.gltf", Vector3(-9.0, 0, 3), 1.0, 8)
    _model(DT + "Building_Medium_2_001.gltf", Vector3(9.0, 0, 3), 0.9, -8)
    _model(CARS + "sedan.glb", Vector3(-4.2, 0.1, -2.0), 1.0, 90)
    _model(CARS + "suv.glb", Vector3(4.2, 0.1, -7.0), 1.0, 90)
    _model(CARS + "taxi.glb", Vector3(-4.2, 0.1, 3.5), 1.0, 90)
    _model(NATURE + "CommonTree_1.gltf", Vector3(-6.0, 0, -3), 1.35)
    _model(NATURE + "CommonTree_3.gltf", Vector3(6.0, 0, -4), 1.30)
    _model(NATURE + "Pine_5.gltf", Vector3(-6.0, 0, 6), 1.15)
    _model(DT + "Prop_Planter_Single.gltf", Vector3(4.8, 0, 4.0), 1.0)
    _model(NATURE + "Bush_Common_Flowers.gltf", Vector3(4.8, 0.25, 4.0), 0.65)
    for z in range(-15, 12, 3):
        _box("road_lane_dash", Vector3(0, 0.025, float(z)), Vector3(0.12, 0.025, 1.25), Color(0.88,0.84,0.70))
    _box("shop_sign_left", Vector3(-8.9, 3.2, -2.5), Vector3(2.8, 0.65, 0.12), Color(0.04,0.32,0.40))
    _label_at("CALDER MARKET", Vector3(-10.0, 3.1, -2.35), Color(1,0.94,0.78), 24)
    _box("shop_sign_right", Vector3(8.8, 3.2, -4.5), Vector3(2.8, 0.65, 0.12), Color(0.55,0.22,0.10))
    _label_at("CALDER STORES", Vector3(7.8, 3.1, -4.35), Color(1,0.94,0.78), 24)
    _character(MEN_DIR + "Casual_Hoodie.gltf", Vector3(-0.75, 0.0, 5.0), Color(0.30,0.17,0.11), Color(0.01,0.62,0.72), Color(0.035,0.018,0.012), 1.0, 180)
    _character(WOMEN_DIR + "Formal.gltf", Vector3(0.75, 0.0, 5.2), Color(0.43,0.27,0.18), Color(0.02,0.48,0.43), Color(0.10,0.045,0.022), 1.0, 180)
    _camera(Vector3(0, 2.15, 10.8), Vector3(0, 1.35, -2.5), 66)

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
