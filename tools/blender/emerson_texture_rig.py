# Blender 4.5.x — Emerson private-source build pipeline.
# Inputs (local only): private_refs/hy3d-model-source.glb, private_refs/emerson_front.png
# Output: assets/characters/emerson/emerson.glb
# The source mesh is duplicated, never destructively edited. All generated results
# require visual/weight/animation QA before being called release-ready.

import bpy, bmesh, json, os
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PRIVATE = os.path.join(ROOT, "private_refs")
SOURCE = os.path.join(PRIVATE, "hy3d-model-source.glb")
PHOTO = os.path.join(PRIVATE, "emerson_front.png")
OUT = os.path.join(ROOT, "assets", "characters", "emerson")
GLB = os.path.join(OUT, "emerson.glb")

def mat(name, color, metal=0.0, rough=0.55, emission=None):
    m = bpy.data.materials.new(name); m.use_nodes = True
    m.diffuse_color = (*color, 1)
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (*color, 1)
    p.inputs["Metallic"].default_value = metal
    p.inputs["Roughness"].default_value = rough
    if emission:
        p.inputs["Emission Color"].default_value = (*emission, 1)
        p.inputs["Emission Strength"].default_value = 2.0
    return m

def load_source():
    if not os.path.isfile(SOURCE): raise RuntimeError("Missing private source: "+SOURCE)
    if not os.path.isfile(PHOTO): raise RuntimeError("Missing private front portrait: "+PHOTO)
    bpy.ops.import_scene.gltf(filepath=SOURCE)
    meshes=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    if not meshes: raise RuntimeError("No mesh in source GLB")
    originals=list(meshes)
    for o in originals:
        o.name="Emerson_Source_"+o.name; o.hide_viewport=True; o.hide_render=True
    copies=[]
    for o in originals:
        c=o.copy(); c.data=o.data.copy(); c.name="Emerson_Working_"+o.name
        bpy.context.collection.objects.link(c); c.hide_viewport=False; c.hide_render=False
        c.select_set(True); copies.append(c)
    bpy.context.view_layer.objects.active=copies[0]
    if len(copies)>1: bpy.ops.object.join()
    body=bpy.context.view_layer.objects.active
    body.name="Emerson_Body"; body.data.name="Emerson_BodyMesh"
    return body, originals

def uv_and_materials(body):
    mesh=body.data
    bpy.ops.object.select_all(action="DESELECT"); body.select_set(True)
    bpy.context.view_layer.objects.active=body
    mesh.uv_layers.new(name="Emerson_BodyUV")
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=0.012, area_weight=0.15)
    bpy.ops.object.mode_set(mode="OBJECT")
    skin=mat("Emerson_Skin_PBR",(0.34,0.145,0.095),rough=0.62)
    hair=mat("Emerson_Hair_Black_Curls",(0.012,0.009,0.008),rough=0.8)
    eyes=mat("Emerson_Eyes_DarkBrown",(0.035,0.018,0.012),rough=0.22)
    suit=mat("GilesTech_Suit_Navy",(0.012,0.025,0.052),metal=0.35,rough=0.34)
    gold=mat("GilesTech_Trim_Gold",(0.52,0.31,0.075),metal=0.78,rough=0.24)
    cyan=mat("GilesTech_Lightning_Cyan",(0.01,0.55,0.75),metal=0.2,rough=0.2,emission=(0,0.65,1))
    face=mat("Emerson_Face_FrontProjection",(1,1,1),rough=0.58)
    img=bpy.data.images.load(PHOTO,check_existing=True)
    tex=face.node_tree.nodes.new("ShaderNodeTexImage"); tex.name="PRIVATE_FrontPortrait"; tex.image=img
    uv=face.node_tree.nodes.new("ShaderNodeUVMap"); uv.uv_map="Emerson_HeadUV"
    face.node_tree.links.new(uv.outputs["UV"],tex.inputs["Vector"])
    face.node_tree.links.new(tex.outputs["Color"],face.node_tree.nodes.get("Principled BSDF").inputs["Base Color"])
    mesh.materials.clear()
    for m in (skin,hair,eyes,suit,gold,cyan,face): mesh.materials.append(m)
    xs=[v.co.x for v in mesh.vertices]; ys=[v.co.y for v in mesh.vertices]
    x0,x1=min(xs),max(xs); y0,y1=min(ys),max(ys)
    head0=y0+(y1-y0)*0.84; head1=y0+(y1-y0)*0.995
    headx=[v.co.x for v in mesh.vertices if v.co.y>=head0]
    hx0,hx1=(min(headx),max(headx)) if headx else (x0,x1)
    body_uv=mesh.uv_layers.active
    head_uv=mesh.uv_layers.new(name="Emerson_HeadUV")
    for p in mesh.polygons:
        front_head=p.center.y>=head0 and p.normal.z>0.20
        if front_head:
            p.material_index=6
            for li in p.loop_indices:
                co=mesh.vertices[mesh.loops[li].vertex_index].co
                u=0.20+0.60*(co.x-hx0)/max(1e-6,hx1-hx0)
                v=0.25+0.66*(co.y-head0)/max(1e-6,head1-head0)
                head_uv.data[li].uv=(u,max(0,min(1,v)))
        elif p.center.y>y0+(y1-y0)*0.91:
            p.material_index=1
        else: p.material_index=0
    return {"skin":skin,"hair":hair,"eyes":eyes,"suit":suit,"gold":gold,"cyan":cyan}

def rig_humanoid(body):
    bb=[body.matrix_world@Vector(c) for c in body.bound_box]
    lo=Vector((min(v.x for v in bb),min(v.y for v in bb),min(v.z for v in bb)))
    hi=Vector((max(v.x for v in bb),max(v.y for v in bb),max(v.z for v in bb)))
    cx,cz=(lo.x+hi.x)/2,(lo.z+hi.z)/2; h,w=hi.y-lo.y,hi.x-lo.x
    y=lambda f:lo.y+h*f
    data=bpy.data.armatures.new("Emerson_Mixamo_Armature")
    rig=bpy.data.objects.new("Emerson_Rig",data); bpy.context.collection.objects.link(rig)
    bpy.ops.object.select_all(action="DESELECT"); rig.select_set(True); bpy.context.view_layer.objects.active=rig
    bpy.ops.object.mode_set(mode="EDIT"); bones={}
    def add(n,a,b,parent=None):
        x=data.edit_bones.new(n); x.head=a; x.tail=b
        if parent: x.parent=bones[parent]
        bones[n]=x
    add("Hips",(cx,y(.49),cz),(cx,y(.56),cz))
    add("Spine",(cx,y(.56),cz),(cx,y(.68),cz),"Hips")
    add("Spine1",(cx,y(.68),cz),(cx,y(.77),cz),"Spine")
    add("Spine2",(cx,y(.77),cz),(cx,y(.83),cz),"Spine1")
    add("Neck",(cx,y(.83),cz),(cx,y(.89),cz),"Spine2")
    add("Head",(cx,y(.89),cz),(cx,y(.99),cz),"Neck")
    for side,s in (("Left",-1),("Right",1)):
        add(side+"Shoulder",(cx+s*w*.16,y(.81),cz),(cx+s*w*.34,y(.80),cz),"Spine2")
        add(side+"Arm",(cx+s*w*.34,y(.80),cz),(cx+s*w*.49,y(.68),cz),side+"Shoulder")
        add(side+"ForeArm",(cx+s*w*.49,y(.68),cz),(cx+s*w*.49,y(.57),cz),side+"Arm")
        add(side+"Hand",(cx+s*w*.49,y(.57),cz),(cx+s*w*.50,y(.54),cz),side+"ForeArm")
        add(side+"UpLeg",(cx+s*w*.12,y(.49),cz),(cx+s*w*.13,y(.28),cz),"Hips")
        add(side+"Leg",(cx+s*w*.13,y(.28),cz),(cx+s*w*.13,y(.09),cz),side+"UpLeg")
        add(side+"Foot",(cx+s*w*.13,y(.09),cz),(cx+s*w*.13,y(.035),cz+.10),side+"Leg")
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="DESELECT"); body.select_set(True); rig.select_set(True)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    return rig

def fitted_suit(body,mats):
    shell=body.copy(); shell.data=body.data.copy(); shell.name="Emerson_GilesTech_SuitShell"
    bpy.context.collection.objects.link(shell); shell.data.materials.clear(); shell.data.materials.append(mats["suit"])
    ys=[v.co.y for v in shell.data.vertices]; xs=[v.co.x for v in shell.data.vertices]
    y0,y1=min(ys),max(ys); width=max(xs)-min(xs)
    bm=bmesh.new(); bm.from_mesh(shell.data); remove=[]
    for f in bm.faces:
        c=f.calc_center_median()
        if c.y>y0+(y1-y0)*.84 or c.y<y0+(y1-y0)*.10 or abs(c.x) > width*.43: remove.append(f)
    if remove: bmesh.ops.delete(bm,geom=remove,context="FACES")
    bm.to_mesh(shell.data); bm.free()
    shell.modifiers.new("SuitShell_Thickness","SOLIDIFY").thickness=.003
    return shell

def make_actions(rig):
    clips={
      "Idle":{1:{},16:{"Spine":(.015,0,0)},32:{}},
      "Walk":{1:{"LeftUpLeg":(.32,0,0),"RightUpLeg":(-.32,0,0)},9:{},17:{"LeftUpLeg":(-.32,0,0),"RightUpLeg":(.32,0,0)},25:{}},
      "Run":{1:{"LeftUpLeg":(.62,0,0),"RightUpLeg":(-.62,0,0),"LeftArm":(-.4,0,0),"RightArm":(.4,0,0)},7:{},13:{"LeftUpLeg":(-.62,0,0),"RightUpLeg":(.62,0,0)},19:{}},
      "Jump":{1:{},5:{"LeftUpLeg":(-.3,0,0),"RightUpLeg":(-.3,0,0),"Spine":(-.12,0,0)},12:{"LeftUpLeg":(.18,0,0),"RightUpLeg":(.18,0,0)},20:{}},
      "Dodge":{1:{},4:{"Spine":(.25,0,0),"LeftArm":(-.5,0,0),"RightArm":(.5,0,0)},10:{}},
      "Punch_1":{1:{},4:{"Spine2":(0,0,.25),"RightArm":(-.8,0,0)},8:{}},
      "Lightning_Skill":{1:{},6:{"Spine":(-.18,0,0),"LeftArm":(-.9,0,0),"RightArm":(-.9,0,0)},14:{}},
      "Ultimate":{1:{},8:{"Spine":(-.28,0,0),"LeftArm":(-1.1,0,0),"RightArm":(-1.1,0,0)},16:{}},
      "Victory":{1:{},8:{"LeftArm":(-1.1,0,0),"RightArm":(-1.1,0,0),"Spine":(-.08,0,0)},24:{}}
    }
    rig.animation_data_create()
    for name,frames in clips.items():
        action=bpy.data.actions.new("Emerson_"+name); rig.animation_data.action=action
        for pb in rig.pose.bones:
            pb.rotation_mode="XYZ"; pb.rotation_euler=(0,0,0)
            pb.keyframe_insert(data_path="rotation_euler",frame=1,group=pb.name)
            pb.keyframe_insert(data_path="rotation_euler",frame=max(frames),group=pb.name)
        for frame,pose in frames.items():
            for n,rot in pose.items():
                pb=rig.pose.bones.get(n)
                if pb: pb.rotation_euler=rot; pb.keyframe_insert(data_path="rotation_euler",frame=frame,group=n)
        action.use_fake_user=True
        track=rig.animation_data.nla_tracks.new()
        track.name="Emerson_"+name
        strip=track.strips.new(name,int(action.frame_range[0]),action)
        strip.blend_type="REPLACE"
    rig.animation_data.action=None

def main():
    if not os.path.isfile(PHOTO): raise RuntimeError("Missing private front portrait: "+PHOTO)
    os.makedirs(OUT,exist_ok=True)
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)
    body,originals=load_source(); mats=uv_and_materials(body); rig=rig_humanoid(body)
    fitted_suit(body,mats); make_actions(rig)
    report={"vertices":len(body.data.vertices),"faces":len(body.data.polygons),"bones":len(rig.data.bones),
            "uv_layers":[u.name for u in body.data.uv_layers],"status":"Generated; visual/deformation QA required",
            "likeness_note":"Front-only projection. Left/right/profile reference images are needed for multi-view likeness."}
    with open(os.path.join(OUT,"emerson_build_report.json"),"w") as f: json.dump(report,f,indent=2)
    bpy.ops.object.select_all(action="DESELECT"); body.select_set(True); rig.select_set(True)
    bpy.context.view_layer.objects.active=body
    bpy.ops.export_scene.gltf(filepath=GLB,export_format="GLB",export_animations=True,export_skins=True,export_materials="EXPORT")
    print("EMERSON_BUILD_REPORT",json.dumps(report))
if __name__=="__main__": main()
