import bpy
import math
import os

OUT = os.environ.get("SUPERCELL_OUT", "/root/Supercell-Game/godot/assets/models")
os.makedirs(OUT, exist_ok=True)


def clear_scene():
	bpy.ops.object.select_all(action="SELECT")
	bpy.ops.object.delete(use_global=False)
	for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.armatures):
		pass


def material(name, color, metallic=0.0, roughness=0.55):
	mat = bpy.data.materials.get(name)
	if mat:
		return mat
	mat = bpy.data.materials.new(name)
	mat.diffuse_color = (*color, 1.0)
	mat.use_nodes = True
	bsdf = mat.node_tree.nodes.get("Principled BSDF")
	bsdf.inputs["Base Color"].default_value = (*color, 1.0)
	bsdf.inputs["Metallic"].default_value = metallic
	bsdf.inputs["Roughness"].default_value = roughness
	return mat


def part(name, primitive, location, scale, mat, bone_name=None, vertices=None, skin=False):
	if primitive == "cube":
		bpy.ops.mesh.primitive_cube_add(size=1.0, location=location)
	elif primitive == "sphere":
		bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=1.0, location=location)
	elif primitive == "cylinder":
		bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=1.0, depth=1.0, location=location)
	obj = bpy.context.object
	obj.name = name
	obj.scale = scale
	bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
	obj.data.materials.append(mat)
	if vertices:
		obj.vertex_groups.new(name=bone_name).add(vertices, 1.0, "REPLACE")
	return obj


def create_armature():
	bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
	arm = bpy.context.object
	arm.name = "SUPERCELL_Rig"
	arm.data.name = "SUPERCELL_Rig"
	edit = arm.data.edit_bones
	root = edit[0]
	root.name = "Root"
	root.head = (0, 0, 0)
	root.tail = (0, 0, 0.2)

	def bone(name, head, tail, parent=None):
		b = edit.new(name)
		b.head = head
		b.tail = tail
		if parent:
			b.parent = edit[parent]
			b.use_connect = False
		return b

	bone("Hips", (0, 0, 1.02), (0, 0, 1.32), "Root")
	bone("Spine", (0, 0, 1.32), (0, 0, 1.72), "Hips")
	bone("Chest", (0, 0, 1.72), (0, 0, 1.93), "Spine")
	bone("Head", (0, 0, 1.93), (0, 0, 2.28), "Chest")
	bone("UpperArm_L", (-0.22, 0, 1.82), (-0.62, 0, 1.66), "Chest")
	bone("LowerArm_L", (-0.62, 0, 1.66), (-0.82, 0, 1.30), "UpperArm_L")
	bone("Hand_L", (-0.82, 0, 1.30), (-0.88, 0, 1.10), "LowerArm_L")
	bone("UpperArm_R", (0.22, 0, 1.82), (0.62, 0, 1.66), "Chest")
	bone("LowerArm_R", (0.62, 0, 1.66), (0.82, 0, 1.30), "UpperArm_R")
	bone("Hand_R", (0.82, 0, 1.30), (0.88, 0, 1.10), "LowerArm_R")
	bone("UpperLeg_L", (-0.15, 0, 1.02), (-0.18, 0, 0.58), "Hips")
	bone("LowerLeg_L", (-0.18, 0, 0.58), (-0.18, 0, 0.20), "UpperLeg_L")
	bone("Foot_L", (-0.18, 0, 0.20), (-0.18, -0.16, 0.08), "LowerLeg_L")
	bone("UpperLeg_R", (0.15, 0, 1.02), (0.18, 0, 0.58), "Hips")
	bone("LowerLeg_R", (0.18, 0, 0.58), (0.18, 0, 0.20), "UpperLeg_R")
	bone("Foot_R", (0.18, 0, 0.20), (0.18, -0.16, 0.08), "LowerLeg_R")
	bpy.ops.object.mode_set(mode="OBJECT")
	return arm


def add_weighted_mesh(arm, name, primitive, loc, scale, mat, bone_name):
	obj = part(name, primitive, loc, scale, mat)
	mod = obj.modifiers.new("Armature", "ARMATURE")
	mod.object = arm
	obj.parent = arm
	group = obj.vertex_groups.new(name=bone_name)
	group.add(range(len(obj.data.vertices)), 1.0, "REPLACE")
	return obj


def create_character(style):
	clear_scene()
	arm = create_armature()
	if style == "emerson":
		skin = material("Emerson_Skin", (0.34, 0.17, 0.10), 0.0, 0.6)
		cloth = material("Emerson_Jacket", (0.08, 0.16, 0.28), 0.1, 0.45)
		accent = material("Emerson_Aqua", (0.10, 0.85, 0.95), 0.35, 0.25)
		hair = material("Emerson_Hair", (0.025, 0.018, 0.018), 0.0, 0.7)
	elif style == "diamond":
		skin = material("Diamond_Skin", (0.46, 0.25, 0.15), 0.0, 0.58)
		cloth = material("Diamond_Cloth", (0.48, 0.12, 0.28), 0.05, 0.45)
		accent = material("Diamond_Gold", (1.0, 0.65, 0.18), 0.35, 0.25)
		hair = material("Diamond_Hair", (0.035, 0.018, 0.012), 0.0, 0.65)
	elif style == "echo":
		skin = material("Echo_Core", (0.10, 0.75, 1.0), 0.55, 0.15)
		cloth = material("Echo_Dark", (0.02, 0.08, 0.13), 0.45, 0.22)
		accent = material("Echo_Light", (0.75, 0.95, 1.0), 0.65, 0.12)
		hair = cloth
	else:
		skin = material("Sentinel_Dark", (0.055, 0.09, 0.14), 0.55, 0.24)
		cloth = material("Sentinel_Armor", (0.12, 0.16, 0.22), 0.65, 0.20)
		accent = material("Sentinel_Red", (1.0, 0.12, 0.08), 0.45, 0.18)
		hair = skin

	if style == "echo":
		add_weighted_mesh(arm, "Echo_Core", "sphere", (0, 0, 1.45), (0.34, 0.34, 0.34), skin, "Chest")
		add_weighted_mesh(arm, "Echo_Ring", "cylinder", (0, 0, 1.45), (0.48, 0.48, 0.025), accent, "Chest")
		add_weighted_mesh(arm, "Echo_Shadow", "sphere", (0, 0, 1.42), (0.50, 0.50, 0.50), cloth, "Chest")
		add_weighted_mesh(arm, "Echo_Float_L", "sphere", (-0.32, 0, 1.62), (0.10, 0.10, 0.10), accent, "UpperArm_L")
		add_weighted_mesh(arm, "Echo_Float_R", "sphere", (0.32, 0, 1.62), (0.10, 0.10, 0.10), accent, "UpperArm_R")
	else:
		add_weighted_mesh(arm, "Hips", "cube", (0, 0, 1.03), (0.30, 0.18, 0.30), cloth, "Hips")
		add_weighted_mesh(arm, "Torso", "cube", (0, 0, 1.58), (0.34, 0.20, 0.48), cloth, "Spine")
		add_weighted_mesh(arm, "ChestPlate", "cube", (0, -0.205, 1.62), (0.28, 0.035, 0.32), accent if style == "sentinel" else cloth, "Chest")
		add_weighted_mesh(arm, "Head", "sphere", (0, 0, 2.00), (0.22, 0.20, 0.27), skin, "Head")
		add_weighted_mesh(arm, "Hair", "sphere", (0, 0.03, 2.13), (0.23, 0.21, 0.12), hair, "Head")
		for side, x in (("L", -0.18), ("R", 0.18)):
			add_weighted_mesh(arm, "UpperLeg_" + side, "cylinder", (x, 0, 0.78), (0.105, 0.105, 0.38), cloth, "UpperLeg_" + side)
			add_weighted_mesh(arm, "LowerLeg_" + side, "cylinder", (x, 0, 0.40), (0.085, 0.085, 0.34), skin if style == "diamond" else cloth, "LowerLeg_" + side)
			add_weighted_mesh(arm, "Boot_" + side, "cube", (x, -0.055, 0.12), (0.11, 0.20, 0.10), skin if style == "sentinel" else cloth, "Foot_" + side)
		for side, x in (("L", -0.56), ("R", 0.56)):
			bone = "UpperArm_" + side
			add_weighted_mesh(arm, "UpperArm_" + side, "cylinder", (x, 0, 1.72), (0.075, 0.075, 0.30), cloth, bone)
			bone = "LowerArm_" + side
			add_weighted_mesh(arm, "Forearm_" + side, "cylinder", (x, 0, 1.46), (0.065, 0.065, 0.24), skin, bone)
			add_weighted_mesh(arm, "Hand_" + side, "sphere", (x, 0, 1.18), (0.08, 0.08, 0.10), skin, "Hand_" + side)
		if style == "emerson":
			add_weighted_mesh(arm, "Resonance_Device", "cube", (-0.88, -0.10, 1.22), (0.13, 0.05, 0.16), accent, "Hand_L")
		if style == "diamond":
			add_weighted_mesh(arm, "Diamond_Badge", "cube", (0.30, -0.22, 1.68), (0.08, 0.025, 0.12), accent, "Chest")
			add_weighted_mesh(arm, "Utility_Belt", "cube", (0, -0.19, 1.08), (0.32, 0.035, 0.07), accent, "Hips")
		if style == "sentinel":
			add_weighted_mesh(arm, "Sentinel_Helmet", "sphere", (0, 0, 2.02), (0.25, 0.23, 0.31), cloth, "Head")
			add_weighted_mesh(arm, "Sentinel_Visor", "cube", (0, -0.215, 2.04), (0.19, 0.025, 0.055), accent, "Head")
			add_weighted_mesh(arm, "Shoulder_L", "sphere", (-0.37, 0, 1.84), (0.16, 0.14, 0.16), cloth, "UpperArm_L")
			add_weighted_mesh(arm, "Shoulder_R", "sphere", (0.37, 0, 1.84), (0.16, 0.14, 0.16), cloth, "UpperArm_R")

	# idle, walk and run pose actions
	scene = bpy.context.scene
	scene.frame_start = 1
	pose = arm.pose
	actions = {
		"Idle": [(1,0.0)],
		"Walk": [(1,-0.20),(12,0.20),(24,-0.20)],
		"Run": [(1,-0.40),(8,0.40),(16,-0.40)],
		"Jump": [(1,-0.15),(10,0.35),(20,-0.15)],
		"Victory": [(1,0.0),(15,-1.2),(30,0.0)],
		"Hurt": [(1,0.0),(8,-0.35),(16,0.0)],
	}
	for action_name, frames in actions.items():
		action = bpy.data.actions.new(action_name)
		arm.animation_data_create()
		arm.animation_data.action = action
		for frame, angle in frames:
			scene.frame_set(frame)
			for p in pose.bones:
				p.rotation_mode = "XYZ"
				p.rotation_euler = (0, 0, 0)
				if p.name in ("UpperLeg_L", "LowerLeg_L", "UpperArm_L", "LowerArm_L"):
					p.rotation_euler.x = angle if "Leg" in p.name or action_name not in ("Victory","Hurt") else 0
				if p.name in ("UpperLeg_R", "LowerLeg_R", "UpperArm_R", "LowerArm_R"):
					p.rotation_euler.x = -angle if "Leg" in p.name or action_name not in ("Victory","Hurt") else 0
				if action_name == "Victory" and p.name in ("UpperArm_L","LowerArm_L"):
					p.rotation_euler.x = angle
				if action_name == "Hurt" and p.name == "Spine":
					p.rotation_euler.x = angle
				p.keyframe_insert(data_path="rotation_euler", frame=frame)
		track = arm.animation_data.nla_tracks.new()
		track.name = action_name
		track.strips.new(action_name, int(frames[0][0]), action)
		arm.animation_data_create()
		arm.animation_data.action = action
		scene.render.fps = 24

	# export Idle action as the animation source and embed every action
	arm.animation_data.action = bpy.data.actions["Idle"]
	bpy.ops.export_scene.gltf(
		filepath=os.path.join(OUT, style + ".glb"),
		export_format="GLB",
		export_skins=True,
		export_animations=True,
		export_current_frame=False,
	)


for character in ("emerson", "diamond", "echo", "sentinel"):
	create_character(character)
