extends Node3D

const MEN = ["Beach.gltf", "Casual_2.gltf", "Casual_Hoodie.gltf", "Suit.gltf", "Worker.gltf"]
const WOMEN = ["Casual.gltf", "Formal.gltf", "Punk.gltf", "Suit.gltf", "Worker.gltf"]

func _ready() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.65, 0.72, 0.82)
    env.ambient_light_energy = 0.7
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
    sun.light_energy = 1.4
    add_child(sun)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 2.2, 12)
    add_child(camera)
    camera.look_at(Vector3(0, 1.0, 0))
    camera.current = true

    var floor_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(24, 16)
    floor_mesh.mesh = plane
    var floor_mat := StandardMaterial3D.new()
    floor_mat.albedo_color = Color(0.11, 0.14, 0.18)
    floor_mesh.material_override = floor_mat
    floor_mesh.position.y = -0.04
    add_child(floor_mesh)

    var all_models: Array[String] = []
    for file in MEN:
        all_models.append("res://Review/assets/characters/men/" + file)
    for file in WOMEN:
        all_models.append("res://Review/assets/characters/women/" + file)

    for i in range(all_models.size()):
        var packed := load(all_models[i]) as PackedScene
        if packed == null:
            push_error("Could not import model: " + all_models[i])
            continue
        var actor := packed.instantiate()
        add_child(actor)
        actor.position = Vector3((float(i) - 4.5) * 1.55, 0, 0)
        actor.scale = Vector3.ONE * 0.85
        var label := Label3D.new()
        label.text = all_models[i].get_file().get_basename()
        label.font_size = 30
        label.position = Vector3(0, 2.15, 0)
        label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        actor.add_child(label)

    await get_tree().create_timer(2.0).timeout
    var image := get_viewport().get_texture().get_image()
    var evidence_dir := ProjectSettings.globalize_path("res://Review/evidence")
    DirAccess.make_dir_recursive_absolute(evidence_dir)
    image.save_png(evidence_dir.path_join("cast-lineup.png"))
    get_tree().quit()
