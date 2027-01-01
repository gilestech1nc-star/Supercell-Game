# Blender 4.5.1 packaging, renders and GLB inspection for Emerson V1.
# Run after emerson_texture_rig.py. Private reference assets remain outside Git.
import bpy, json, math, os
from mathutils import Vector
from math import sqrt

ROOT=os.path.abspath(os.path.join(os.path.dirname(__file__),"..",".."))
SRC=os.path.join(ROOT,"assets","characters","emerson","emerson.glb")
OUT=os.path.join(ROOT,"artifacts","emerson_v1")
REND=os.path.join(OUT,"renders")
os.makedirs(REND,exist_ok=True)
if not os.path.isfile(SRC): raise RuntimeError("Missing pipeline GLB: "+SRC)

def reset():
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.meshes,bpy.data.materials,bpy.data.cameras,bpy.data.lights,bpy.data.armatures):
        pass

def bounds(objects):
    pts=[o.matrix_world@Vector(c) for o in objects for c in o.bound_box]
    return (Vector((min(p.x for p in pts),min(p.y for p in pts),min(p.z for p in pts))),
            Vector((max(p.x for p in pts),max(p.y for p in pts),max(p.z for p in pts))))

def create_suit_texture(material):
    size=1024
    img=bpy.data.images.new("GilesTech_Suit_Albedo",width=size,height=size,alpha=True)
    px=[]
    for y in range(size):
        v=y/(size-1)
        for x in range(size):
            u=x/(size-1)
            # Navy ballistic fabric with cyan energy rails and restrained gold piping.
            cyan=abs(v-(0.18+0.64*u))<0.012 or abs(v-(0.82-0.64*u))<0.006
            gold=(u<0.018 or u>0.982 or v<0.018 or v>0.982)
            if gold: c=(0.58,0.36,0.09,1)
            elif cyan: c=(0.02,0.55,0.78,1)
            else:
                weave=0.018*((x//5+y//5)%2)
                c=(0.012+weave,0.026+weave,0.055+weave,1)
            px.extend(c)
    img.pixels.foreach_set(px); img.pack()
    nodes=material.node_tree.nodes; links=material.node_tree.links
    bsdf=nodes.get("Principled BSDF")
    tex=nodes.new("ShaderNodeTexImage"); tex.name="GilesTech_Suit_Albedo"; tex.image=img
    links.new(tex.outputs["Color"],bsdf.inputs["Base Color"])
    img.filepath_raw=os.path.join(OUT,"suit_albedo.png"); img.file_format="PNG"; img.save()
    return img

def save_face_texture(material):
    for node in material.node_tree.nodes:
        if node.type=="TEX_IMAGE" and node.image:
            image=node.image
            image.filepath_raw=os.path.join(OUT,"face_albedo.png")
            image.file_format="PNG"; image.save()
            return image
    raise RuntimeError("No image texture found in Emerson face projection material")

def camera_at(name,location,target,ortho):
    data=bpy.data.cameras.new(name); cam=bpy.data.objects.new(name,data); bpy.context.collection.objects.link(cam)
    cam.location=location; cam.rotation_euler=(Vector(target)-cam.location).to_track_quat("-Z","Y").to_euler()
    data.type="ORTHO"; data.ortho_scale=ortho; data.lens=55
    return cam

def setup_lighting(center,span):
    world=bpy.data.worlds.new("EmersonStudioWorld") if not bpy.data.worlds else bpy.data.worlds[0]
    bpy.context.scene.world=world; world.use_nodes=True
    world.node_tree.nodes["Background"].inputs["Color"].default_value=(0.035,0.05,0.08,1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value=0.55
    specs=[((4,5,5),1800,5.0),((-4,3,2),1300,4.0),((0,4,-4),1600,3.5)]
    for i,(loc,power,size) in enumerate(specs):
        d=bpy.data.lights.new("Emerson_Key_"+str(i),"AREA"); d.energy=power; d.shape="DISK"; d.size=size
        o=bpy.data.objects.new(d.name,d); bpy.context.collection.objects.link(o); o.location=(center.x+loc[0]*span,center.y+loc[1]*span,center.z+loc[2]*span)
        o.rotation_euler=(Vector(center)-o.location).to_track_quat("-Z","Y").to_euler()

def render_view(scene,cam,path,res=(1000,1200)):
    scene.camera=cam; scene.render.resolution_x=res[0]; scene.render.resolution_y=res[1]; scene.render.resolution_percentage=100
    scene.render.image_settings.file_format="PNG"; scene.render.filepath=path
    bpy.ops.render.render(write_still=True)

def composite_strip(paths,outpath):
    images=[bpy.data.images.load(p,check_existing=True) for p in paths]
    w,h=images[0].size; strip=bpy.data.images.new("Emerson_Turntable_Strip",width=w*len(images),height=h,alpha=True)
    allpx=[]
    for y in range(h):
        for im in images:
            row=[]
            for x in range(w):
                idx=(y*w+x)*4
                row.extend(im.pixels[idx:idx+4])
            allpx.extend(row)
    strip.pixels.foreach_set(allpx); strip.filepath_raw=outpath; strip.file_format="PNG"; strip.save()

reset()
bpy.ops.import_scene.gltf(filepath=SRC)
meshes=[o for o in bpy.context.scene.objects if o.type=="MESH"]
rigs=[o for o in bpy.context.scene.objects if o.type=="ARMATURE"]
if not meshes: raise RuntimeError("Generated GLB contains no mesh")
body=next((o for o in meshes if "Emerson_Body" in o.name),meshes[0])
shell=next((o for o in meshes if "SuitShell" in o.name),None)
if shell is None: raise RuntimeError("Generated GLB has no separate suit shell")
face_mat=next((m for m in bpy.data.materials if "Face_FrontProjection" in m.name),None)
suit_mat=next((m for m in bpy.data.materials if "Suit_Navy" in m.name),None)
if face_mat is None or suit_mat is None: raise RuntimeError("Expected face/suit materials missing")
face_img=save_face_texture(face_mat); suit_img=create_suit_texture(suit_mat)

lo,hi=bounds([body]); center=(lo+hi)*0.5; span=max(hi.x-lo.x,hi.y-lo.y,hi.z-lo.z)
if span<=0: raise RuntimeError("Invalid mesh bounds")
# Add a small raised GilesTech E badge at the chest, oriented toward +Z.
font=bpy.data.curves.new("GilesTech_E_Chest_Emblem","FONT"); font.body="E"; font.size=0.20*span; font.extrude=0.012*span
emblem=bpy.data.objects.new("GilesTech_E_Chest_Emblem",font); bpy.context.collection.objects.link(emblem)
emblem.location=(center.x-0.055*span,lo.y+0.66*(hi.y-lo.y),hi.z+0.012*span)
gold=next((m for m in bpy.data.materials if "Trim_Gold" in m.name),None)
if gold: font.materials.append(gold)
bpy.context.view_layer.objects.active=emblem; emblem.select_set(True); bpy.ops.object.convert(target="MESH"); emblem=bpy.context.object

scene=bpy.context.scene
scene.render.engine="BLENDER_EEVEE_NEXT"; scene.render.image_settings.file_format="PNG"
scene.render.resolution_percentage=100
scene.view_settings.view_transform="AgX"
scene.render.film_transparent=False
setup_lighting(center,span)
dist=span*2.8
front=camera_at("Emerson_Front_Camera",(center.x,center.y,hi.z+dist),center,span*1.55)
left=camera_at("Emerson_Left_Camera",(lo.x-dist,center.y,center.z),center,span*1.55)
right=camera_at("Emerson_Right_Camera",(hi.x+dist,center.y,center.z),center,span*1.55)
back=camera_at("Emerson_Back_Camera",(center.x,center.y,lo.z-dist),center,span*1.55)
face_target=Vector((center.x,lo.y+0.92*(hi.y-lo.y),center.z))
facecam=camera_at("Emerson_Face_Closeup",(face_target.x,face_target.y,hi.z+span*0.65),face_target,span*0.43)
views=[("front",front),("left",left),("right",right),("back",back),("face_closeup",facecam)]
for name,cam in views:
    render_view(scene,cam,os.path.join(REND,name+".png"),(1000,1200) if name!="face_closeup" else (1200,1200))
composite_strip([os.path.join(REND,n+".png") for n in ("front","left","right","back")],os.path.join(REND,"turntable_strip.png"))

# Export final GLB with packed face/suit textures and chest emblem.
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,"emerson_textured_rigged.glb"),
    export_format="GLB",export_animations=True,export_skins=True,export_materials="EXPORT",
    export_image_format="AUTO",export_nla_strips=True)

report={
 "source_glb":"assets/characters/emerson/emerson.glb",
 "output_glb":"artifacts/emerson_v1/emerson_textured_rigged.glb",
 "vertices":len(body.data.vertices),
 "faces":len(body.data.polygons),
 "uv_layers":[u.name for u in body.data.uv_layers],
 "materials":[m.name for m in bpy.data.materials if m.users>0],
 "armature_count":len(rigs),
 "bones":([b.name for b in rigs[0].data.bones] if rigs else []),
 "armature_modifier_count":sum(1 for o in meshes for m in o.modifiers if m.type=="ARMATURE"),
 "face_texture":"face_albedo.png",
 "suit_texture":"suit_albedo.png",
 "renders":[os.path.relpath(os.path.join(REND,n+".png"),ROOT) for n,_ in views]+["artifacts/emerson_v1/renders/turntable_strip.png"],
 "scale_units":"Source GLB units assumed metres; height="+str(round(hi.y-lo.y,4)),
 "notes":"Front-only facial photo projection; side views are base skin material, not true multi-view likeness. Render review remains required."
}
with open(os.path.join(OUT,"inspection_report.json"),"w",encoding="utf-8") as f: json.dump(report,f,indent=2)
for p in (os.path.join(OUT,"emerson_textured_rigged.glb"),os.path.join(OUT,"face_albedo.png"),os.path.join(OUT,"suit_albedo.png")):
    if not os.path.isfile(p) or os.path.getsize(p)==0: raise RuntimeError("Missing generated output: "+p)
print("EMERSON_V1_REPORT",json.dumps(report,indent=2))
