# SUPERCELL Calder character + street-prop generator
# Blender 4.2+ | Original procedural source assets | No external asset dependencies.
# Run from Blender's Scripting workspace. Exports FBX files to ~/SUPERCELL_Character_Exports.
import bpy
import math
import os
from mathutils import Vector

OUT = os.path.join(os.path.expanduser("~"), "SUPERCELL_Character_Exports")
os.makedirs(OUT, exist_ok=True)

def ensure_fbx_exporter():
    # Blender 4.2+ distributes some IO add-ons through its extension system.
    try:
        bpy.ops.preferences.addon_enable(module="io_scene_fbx")
    except Exception as exc:
        print("FBX add-on enable note:", exc)
    if not hasattr(bpy.ops.export_scene, "fbx"):
        raise RuntimeError("Blender FBX exporter is unavailable. Enable/install the official io_scene_fbx extension and rerun.")


def clear_scene():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    # Remove fake-user animation actions as well, so the second character export
    # cannot accidentally include the first character's takes.
    for action_data in list(bpy.data.actions):
        bpy.data.actions.remove(action_data)
    for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.materials, bpy.data.armatures):
        for block in list(datablocks):
            if block.users == 0:
                datablocks.remove(block)

def material(name, color, metallic=0.0, roughness=0.72):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1.0)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return m

def apply_object_transform(obj):
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    obj.select_set(False)

def make_sphere(name, loc, scale, mat, group, parts):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    obj.data.materials.append(mat)
    apply_object_transform(obj)
    parts.append((obj, group))
    return obj

def make_capsule(name, a, b, radius, mat, group, parts, depth_scale=1.0):
    mid = (Vector(a) + Vector(b)) * 0.5
    length = (Vector(b) - Vector(a)).length
    obj = make_sphere(name, mid, (radius, radius * depth_scale, length * 0.5 + radius * 0.55), mat, group, parts)
    # Keep the mesh in its world-space bind pose. The segment is intentionally
    # capsule-like and vertical; the rig controls limb motion after export.
    return obj

def create_character_actions(rig):
    # Simple authored starter motion on the generated humanoid rig.
    # These are blocking clips for integration, not final performance animation.
    def action(name, frames, pose_map):
        rig.animation_data_create()
        act = bpy.data.actions.new(name=name)
        rig.animation_data.action = act
        for pb in rig.pose.bones:
            pb.rotation_mode = 'XYZ'
            pb.rotation_euler = (0.0, 0.0, 0.0)
            pb.keyframe_insert(data_path="rotation_euler", frame=frames[0], group=pb.name)
            pb.keyframe_insert(data_path="rotation_euler", frame=frames[-1], group=pb.name)
        for frame, values in pose_map.items():
            for bone_name, rotation in values.items():
                pb = rig.pose.bones.get(bone_name)
                if pb:
                    pb.rotation_euler = rotation
                    pb.keyframe_insert(data_path="rotation_euler", frame=frame, group=bone_name)
        act.use_fake_user = True
        return act

    action("Idle", [1, 30, 60], {
        30: {"Chest": (0.015, 0.0, 0.0), "Head": (0.0, 0.012, 0.0)}
    })
    action("Walk", [1, 11, 21, 31, 41], {
        11: {"LeftUpperLeg": (0.42,0,0), "RightUpperLeg": (-0.42,0,0),
             "LeftUpperArm": (-0.28,0,0), "RightUpperArm": (0.28,0,0),
             "LeftLowerLeg": (-0.16,0,0), "RightLowerLeg": (0.10,0,0)},
        21: {},
        31: {"LeftUpperLeg": (-0.42,0,0), "RightUpperLeg": (0.42,0,0),
             "LeftUpperArm": (0.28,0,0), "RightUpperArm": (-0.28,0,0),
             "LeftLowerLeg": (0.10,0,0), "RightLowerLeg": (-0.16,0,0)}
    })
    action("Run", [1, 9, 17, 25, 33], {
        9: {"LeftUpperLeg": (0.72,0,0), "RightUpperLeg": (-0.72,0,0),
            "LeftUpperArm": (-0.58,0,0), "RightUpperArm": (0.58,0,0),
            "LeftLowerLeg": (-0.32,0,0), "RightLowerLeg": (0.18,0,0)},
        17: {},
        25: {"LeftUpperLeg": (-0.72,0,0), "RightUpperLeg": (0.72,0,0),
             "LeftUpperArm": (0.58,0,0), "RightUpperArm": (-0.58,0,0),
             "LeftLowerLeg": (0.18,0,0), "RightLowerLeg": (-0.32,0,0)}
    })
    action("Jump", [1, 8, 18], {
        8: {"LeftUpperLeg": (-0.25,0,0), "RightUpperLeg": (-0.25,0,0),
            "LeftUpperArm": (0.55,0,0), "RightUpperArm": (0.55,0,0),
            "LeftLowerArm": (-0.35,0,0), "RightLowerArm": (-0.35,0,0)},
        18: {}
    })
    action("Pulse", [1, 6, 16], {
        6: {"Chest": (-0.12,0,0), "LeftUpperArm": (-0.38,0,0),
            "RightUpperArm": (-0.38,0,0), "Head": (-0.05,0,0)},
        16: {}
    })
    action("Talk", [1, 12, 24], {
        12: {"RightUpperArm": (0.0,0.0,0.28), "RightLowerArm": (-0.18,0,0),
             "Head": (0.0,0.04,0.0)},
        24: {}
    })

def make_character(label, palette):
    clear_scene()
    skin = material(label+"_Skin", palette["skin"])
    jacket = material(label+"_Jacket", palette["jacket"], 0.0, 0.82)
    shirt = material(label+"_Shirt", palette["shirt"])
    trousers = material(label+"_Trousers", palette["trousers"])
    shoes = material(label+"_Shoes", (0.045, 0.055, 0.07))
    hair = material(label+"_Hair", palette["hair"])
    accent = material(label+"_Accent", palette["accent"], 0.18, 0.48)
    eye = material(label+"_Eyes", (0.025, 0.03, 0.035), 0.0, 0.25)
    parts = []

    arm_data = bpy.data.armatures.new(label+"_HumanoidRig")
    rig = bpy.data.objects.new(label+"_Rig", arm_data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bones = {}
    def bone(name, head, tail, parent=None):
        b = arm_data.edit_bones.new(name)
        b.head = head
        b.tail = tail
        if parent:
            b.parent = bones[parent]
        bones[name] = b
    bone("Hips", (0,0,0.91), (0,0,1.04))
    bone("Spine", (0,0,1.04), (0,0,1.22), "Hips")
    bone("Chest", (0,0,1.22), (0,0,1.39), "Spine")
    bone("Neck", (0,0,1.39), (0,0,1.53), "Chest")
    bone("Head", (0,0,1.53), (0,0,1.78), "Neck")
    for side, x, prefix in (("L",-1,"Left"),("R",1,"Right")):
        bone(prefix+"Shoulder", (x*0.12,0,1.36), (x*0.23,0,1.34), "Chest")
        bone(prefix+"UpperArm", (x*0.23,0,1.34), (x*0.31,0,1.10), prefix+"Shoulder")
        bone(prefix+"LowerArm", (x*0.31,0,1.10), (x*0.34,0,0.91), prefix+"UpperArm")
        bone(prefix+"Hand", (x*0.34,0,0.91), (x*0.35,-0.01,0.82), prefix+"LowerArm")
        bone(prefix+"UpperLeg", (x*0.105,0,0.94), (x*0.11,0,0.52), "Hips")
        bone(prefix+"LowerLeg", (x*0.11,0,0.52), (x*0.11,0,0.13), prefix+"UpperLeg")
        bone(prefix+"Foot", (x*0.11,0,0.13), (x*0.11,-0.17,0.07), prefix+"LowerLeg")
    bpy.ops.object.mode_set(mode='OBJECT')
    rig.select_set(False)

    # Torso layers and head
    make_sphere(label+"_JacketTorso", (0,0,1.27), (0.245,0.145,0.29), jacket, "Chest", parts)
    make_sphere(label+"_ShirtFront", (0,-0.132,1.27), (0.125,0.028,0.235), shirt, "Chest", parts)
    make_sphere(label+"_Pelvis", (0,0,0.98), (0.205,0.13,0.14), trousers, "Hips", parts)
    make_sphere(label+"_Neck", (0,0,1.50), (0.075,0.075,0.105), skin, "Neck", parts)
    make_sphere(label+"_Head", (0,-0.005,1.66), (0.145,0.13,0.19), skin, "Head", parts)
    make_sphere(label+"_HairCap", (0,0.005,1.79), (0.15,0.135,0.085), hair, "Head", parts)
    make_sphere(label+"_HairBack", (0,0.075,1.68), (0.14,0.09,0.15), hair, "Head", parts)
    for x in (-0.052,0.052):
        make_sphere(label+"_Eye", (x,-0.128,1.68), (0.018,0.012,0.022), eye, "Head", parts)
    # Arms, hands, trousers and shoes
    for side, x, prefix in (("L",-1,"Left"),("R",1,"Right")):
        make_sphere(label+"_"+prefix+"Shoulder", (x*0.225,0,1.35), (0.105,0.12,0.12), jacket, prefix+"Shoulder", parts)
        make_capsule(label+"_"+prefix+"UpperSleeve", (x*0.25,0,1.31), (x*0.31,0,1.11), 0.078, jacket, prefix+"UpperArm", parts)
        make_capsule(label+"_"+prefix+"Forearm", (x*0.31,0,1.10), (x*0.34,0,0.91), 0.064, jacket, prefix+"LowerArm", parts)
        make_sphere(label+"_"+prefix+"Hand", (x*0.35,-0.015,0.85), (0.055,0.052,0.075), skin, prefix+"Hand", parts)
        make_capsule(label+"_"+prefix+"Thigh", (x*0.105,0,0.89), (x*0.11,0,0.53), 0.105, trousers, prefix+"UpperLeg", parts)
        make_capsule(label+"_"+prefix+"Shin", (x*0.11,0,0.50), (x*0.11,0,0.14), 0.075, trousers, prefix+"LowerLeg", parts)
        make_sphere(label+"_"+prefix+"Boot", (x*0.11,-0.075,0.09), (0.085,0.16,0.07), shoes, prefix+"Foot", parts)
    # Subtle costume identifiers
    make_sphere(label+"_ChestAccent", (0.0,-0.153,1.37), (0.026,0.012,0.11), accent, "Chest", parts)
    if label == "Diamond":
        make_sphere(label+"_ShoulderBadge", (-0.19,-0.112,1.35), (0.045,0.018,0.045), accent, "Chest", parts)
        make_sphere(label+"_NeckScarf", (0,-0.12,1.48), (0.105,0.028,0.045), accent, "Chest", parts)

    # Join mesh pieces while preserving named vertex groups and material slots.
    objects = [p[0] for p in parts]
    for obj, group in parts:
        vg = obj.vertex_groups.new(name=group)
        vg.add(list(range(len(obj.data.vertices))), 1.0, 'REPLACE')
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.object.join()
    mesh = bpy.context.object
    mesh.name = label+"_Mesh"
    mod = mesh.modifiers.new("Deform with "+label+"_Rig", 'ARMATURE')
    mod.object = rig
    mesh.parent = rig
    mesh.matrix_parent_inverse = rig.matrix_world.inverted()
    rig.name = label+"_Armature"
    rig.data.name = label+"_HumanoidAvatar"
    rig.show_in_front = True
    create_character_actions(rig)
    rig["Character"] = label
    rig["RigType"] = "Humanoid"
    mesh["AssetStatus"] = "Original procedural starter model; requires artistic polish and animation."
    # Select only this character for FBX export.
    bpy.ops.object.select_all(action='DESELECT')
    rig.select_set(True)
    mesh.select_set(True)
    bpy.context.view_layer.objects.active = rig
    fbx_path = os.path.join(OUT, label+".fbx")
    bpy.ops.export_scene.fbx(filepath=fbx_path, use_selection=True, apply_unit_scale=True,
        apply_scale_options='FBX_SCALE_ALL', axis_forward='-Z', axis_up='Y',
        add_leaf_bones=False, bake_anim=True, bake_anim_use_nla_strips=False,
        bake_anim_use_all_actions=True, bake_anim_force_startend_keying=True,
        bake_anim_step=1.0, bake_anim_simplify_factor=0.0,
        object_types={'ARMATURE','MESH'})
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, label+"_Source.blend"))
    print("Exported character:", fbx_path)

def bevelled_box(name, loc, dims, mat, bevel=0.035):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o=bpy.context.object; o.name=name; o.dimensions=dims
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(mat)
    if bevel:
        mod=o.modifiers.new("Soft edge highlights","BEVEL"); mod.width=bevel; mod.segments=2
        o.modifiers.new("Weighted corner normals","WEIGHTED_NORMAL")
    return o

def cylinder(name, loc, radius, depth, mat, vertices=16):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc)
    o=bpy.context.object; o.name=name; o.data.materials.append(mat)
    return o

def export_prop(name, builder):
    clear_scene()
    builder()
    bpy.ops.object.select_all(action='SELECT')
    bpy.context.view_layer.objects.active=bpy.context.selected_objects[0]
    path=os.path.join(OUT, name+".fbx")
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, apply_unit_scale=True,
        apply_scale_options='FBX_SCALE_ALL', axis_forward='-Z', axis_up='Y',
        add_leaf_bones=False, bake_anim=False, object_types={'MESH'})
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, name+"_Source.blend"))
    print("Exported prop:", path)

def kiosk():
    concrete=material("Kiosk_Concrete",(0.22,0.26,0.29)); blue=material("Kiosk_Blue",(0.035,0.22,0.32))
    glass=material("Kiosk_Glass",(0.12,0.34,0.40),0.15,0.25); gold=material("Kiosk_Warm",(0.85,0.48,0.16))
    bevelled_box("Kiosk body",(0,0,1.25),(2.8,2.0,2.5),concrete)
    bevelled_box("Kiosk roof",(0,0,2.58),(3.05,2.2,0.16),blue)
    bevelled_box("Serving counter",(0,-1.02,1.05),(2.25,0.16,0.12),gold)
    bevelled_box("Front glass",(0,-1.015,1.78),(2.2,0.035,0.8),glass,0.01)
    bevelled_box("Side service door",(1.22,-0.2,1.25),(0.12,1.1,2.25),blue)
    bevelled_box("Sign panel",(0,-1.12,2.36),(1.55,0.06,0.22),gold,0.01)

def bench():
    wood=material("Bench_Wood",(0.34,0.19,0.105)); metal=material("Bench_Metal",(0.075,0.095,0.12),0.72,0.35)
    for i in range(4):
        bevelled_box("Seat slat "+str(i), (0, -0.23+i*0.15, 0.56),(1.75,0.12,0.09),wood,0.018)
    for i in range(3):
        bevelled_box("Back slat "+str(i),(0,0.43,0.88+i*0.16),(1.75,0.09,0.105),wood,0.018)
    for x in (-0.68,0.68):
        bevelled_box("Bench leg",(x,0.05,0.28),(0.09,0.75,0.55),metal)
        bevelled_box("Bench foot",(x,-0.05,0.06),(0.13,0.9,0.07),metal)

def streetlight():
    metal=material("Streetlight_Metal",(0.10,0.13,0.16),0.78,0.3); lamp=material("Streetlight_Lens",(0.72,0.82,0.78),0.1,0.3)
    cylinder("Pole",(0,0,2.2),0.075,4.4,metal)
    cylinder("Base",(0,0,0.16),0.19,0.32,metal)
    bevelled_box("Arm",(0.45,0,4.25),(1.0,0.09,0.09),metal)
    bevelled_box("Lamp housing",(0.92,0,4.16),(0.42,0.32,0.14),metal)
    bevelled_box("Lamp lens",(0.92,-0.01,4.075),(0.34,0.25,0.035),lamp,0.01)

def planter():
    stone=material("Planter_Stone",(0.26,0.30,0.30)); soil=material("Planter_Soil",(0.11,0.075,0.045)); leaf=material("Planter_Leaves",(0.12,0.28,0.16))
    bevelled_box("Planter body",(0,0,0.38),(1.55,0.85,0.72),stone)
    bevelled_box("Soil",(0,0,0.76),(1.38,0.69,0.06),soil,0.01)
    for x,y,z in [(-0.38,-0.12,1.02),(0.0,0.12,1.13),(0.38,-0.1,1.0),(-0.12,-0.22,0.98)]:
        cylinder("Plant stem",(x,y,z-0.12),0.025,0.32,leaf,8)
        make_leaf=bpy.ops.mesh.primitive_uv_sphere_add(segments=8, ring_count=6, radius=0.22, location=(x,y,z))
        bpy.context.object.name="Leaf cluster"; bpy.context.object.scale=(0.65,0.65,1.0); bpy.context.object.data.materials.append(leaf)

def ac_unit():
    body=material("AC_Casing",(0.55,0.59,0.61)); dark=material("AC_Vent",(0.12,0.15,0.17),0.2,0.4)
    bevelled_box("Outdoor AC casing",(0,0,0),(1.25,0.48,0.82),body)
    cylinder("Fan grille",(0,-0.255,0),0.26,0.035,dark,24)
    for i in range(8):
        a=i*math.pi/4
        bevelled_box("Vent",(0.45,0.255, -0.25+i*0.07),(0.32,0.025,0.025),dark,0.005)

def water_tank():
    tank=material("Tank_Polymer",(0.28,0.38,0.42),0.05,0.5); metal=material("Tank_Support",(0.12,0.15,0.17),0.7,0.35)
    cylinder("Water tank",(0,0,1.0),0.78,1.8,tank,24)
    cylinder("Tank lid",(0,0,1.94),0.8,0.12,metal,24)
    for x in (-0.48,0.48):
        for y in (-0.48,0.48):
            bevelled_box("Tank stand",(x,y,0.42),(0.075,0.075,0.9),metal,0.01)
    cylinder("Outlet pipe",(0,-0.78,0.5),0.055,0.45,metal,12)

if __name__ == "__main__":
    ensure_fbx_exporter()
    make_character("Emerson", {
        "skin":(0.39,0.22,0.15), "jacket":(0.045,0.18,0.25),
        "shirt":(0.72,0.72,0.66), "trousers":(0.10,0.13,0.17),
        "hair":(0.045,0.035,0.03), "accent":(0.035,0.62,0.78)})
    character_palettes = {
        "Diamond": {"skin":(0.28,0.15,0.105), "jacket":(0.25,0.12,0.31), "shirt":(0.78,0.70,0.57), "trousers":(0.12,0.13,0.18), "hair":(0.035,0.025,0.025), "accent":(0.83,0.48,0.16)},
        "Lawrencia": {"skin":(0.36,0.20,0.14), "jacket":(0.12,0.27,0.29), "shirt":(0.82,0.76,0.66), "trousers":(0.13,0.16,0.19), "hair":(0.045,0.028,0.022), "accent":(0.20,0.72,0.66)},
        "Mary-Ann": {"skin":(0.43,0.27,0.19), "jacket":(0.34,0.16,0.24), "shirt":(0.86,0.79,0.70), "trousers":(0.16,0.14,0.19), "hair":(0.055,0.035,0.028), "accent":(0.90,0.48,0.53)},
        "Tony": {"skin":(0.31,0.17,0.12), "jacket":(0.19,0.22,0.25), "shirt":(0.70,0.73,0.72), "trousers":(0.10,0.12,0.15), "hair":(0.035,0.026,0.022), "accent":(0.88,0.53,0.20)},
        "Patrick": {"skin":(0.38,0.23,0.16), "jacket":(0.16,0.22,0.34), "shirt":(0.78,0.78,0.74), "trousers":(0.11,0.14,0.20), "hair":(0.04,0.03,0.025), "accent":(0.30,0.55,0.88)},
        "Patrice": {"skin":(0.38,0.23,0.16), "jacket":(0.28,0.18,0.31), "shirt":(0.78,0.78,0.74), "trousers":(0.13,0.13,0.18), "hair":(0.04,0.03,0.025), "accent":(0.72,0.45,0.83)},
        "Hubert": {"skin":(0.33,0.19,0.13), "jacket":(0.25,0.25,0.20), "shirt":(0.76,0.72,0.61), "trousers":(0.14,0.15,0.13), "hair":(0.05,0.04,0.03), "accent":(0.68,0.61,0.35)},
        "Harrison": {"skin":(0.40,0.24,0.17), "jacket":(0.12,0.20,0.25), "shirt":(0.75,0.75,0.72), "trousers":(0.10,0.13,0.16), "hair":(0.04,0.03,0.025), "accent":(0.20,0.63,0.78)}
    }
    for character_name, palette in character_palettes.items():
        make_character(character_name, palette)
    export_prop("Calder_Kiosk_07", kiosk)
    export_prop("Calder_Transit_Bench", bench)
    export_prop("Calder_Streetlight", streetlight)
    export_prop("Calder_Planter", planter)
    export_prop("Calder_Rooftop_AC", ac_unit)
    export_prop("Calder_Water_Tank", water_tank)
    print("SUPERCELL export batch complete:", OUT)
