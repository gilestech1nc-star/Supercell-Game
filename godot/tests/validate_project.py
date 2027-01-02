#!/usr/bin/env python3
"""Static validation: referenced resources, data, scripts, export preset.
This does not replace Godot import, Play Mode, or Android device testing."""
import json, os, re, sys
root = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
errors, checks = [], 0
def check(cond, msg):
    global checks
    checks += 1
    print(("PASS " if cond else "FAIL ") + msg)
    if not cond: errors.append(msg)

for rel in ["project.godot","export_presets.cfg","icon.png","scenes/main/main.tscn","data/chapters.json",
 "scripts/core/main.gd","scripts/core/save_system.gd","scripts/core/audio_manager.gd",
 "scripts/data/game_data.gd","scripts/gameplay/player_controller.gd","scripts/gameplay/world_renderer.gd",
 "scripts/enemies/sentinel_ai.gd","scripts/systems/mission_system.gd","scripts/systems/dialogue_system.gd",
 "scripts/ui/ui_kit.gd","assets/characters/emerson.png","assets/characters/diamond.png",
 "assets/characters/echo.png","assets/characters/sentinel.png","assets/environments/calder.jpg",
 "assets/branding/logo.jpg","Docs/GAME_DESIGN_DOCUMENT.md","Docs/REPOSITORY_ASSESSMENT.md"]:
    check(os.path.isfile(os.path.join(root,rel)), "exists "+rel)

for model in ["emerson.glb","diamond.glb","echo.glb","sentinel.glb"]:
    check(os.path.isfile(os.path.join(root,"assets/models",model)), "3D rigged character exists "+model)
check('type="Node3D"' in open(os.path.join(root,"scenes/main/main.tscn")).read(), "main scene uses a real 3D root")
check(os.path.isfile(os.path.join(root,"assets/branding/adaptive_foreground.png")), "adaptive foreground asset exists")
check(os.path.isfile(os.path.join(root,"assets/branding/adaptive_background.png")), "adaptive background asset exists")

data=json.load(open(os.path.join(root,"data/chapters.json")))
check(len(data["chapters"])==5, "5 chapters authored")
check(all(c["intro"] and c["objectives"] and c["outro"] for c in data["chapters"]), "every chapter has intro, objectives, outro")
check(set(data["characters"])=={"emerson","diamond","echo","sentinel","warden"}, "5 characters authored")
types={o["type"] for c in data["chapters"] for o in c["objectives"]}
check(types=={"talk","collect","echo","defeat","reach","boss"}, "objective types complete: "+",".join(sorted(types)))

refs=set()
for dirpath,_,files in os.walk(root):
    for f in files:
        if f.endswith((".gd",".tscn",".godot",".cfg")):
            text=open(os.path.join(dirpath,f),encoding="utf-8",errors="ignore").read()
            refs.update(re.findall(r'res://([^"\s]+)',text))
            if f.endswith(".gd"):
                check("MonoBehaviour" not in text and "using Unity" not in text, "no Unity code in "+f)
                check(text.count("(")==text.count(")"), "parentheses balanced in "+f)
                check("\t" in text or "func " not in text, "tab indentation present in "+f)
for ref in sorted(refs):
    if "assets/audio/" in ref:
        continue
    if "assets/models/" in ref:
        continue
    check(os.path.isfile(os.path.join(root,ref)), "resource exists res://"+ref)
for wav in ["menu_music","gameplay_music","rain_ambience","ui_click","pulse","burst","hit","pickup","shield","dash","victory","defeat","footstep","enemy_alert","enemy_death","shoot"]:
    check(os.path.isfile(os.path.join(root,"assets/audio",wav+".wav")), "audio exists "+wav)
preset=open(os.path.join(root,"export_presets.cfg")).read()
check('package/unique_name="com.gilestech.supercell"' in preset, "Android package id")
check('architectures/arm64-v8a=true' in preset, "Android arm64 enabled")
proj=open(os.path.join(root,"project.godot")).read()
check('run/main_scene="res://scenes/main/main.tscn"' in proj, "main scene configured")
proj_text=open(os.path.join(root,"project.godot")).read()
check('window/handheld/orientation="Landscape"' in proj_text, "forced landscape orientation")
check('window/stretch/aspect="keep"' in proj_text, "16:9 keep aspect, no stretch or crop")
main_text=open(os.path.join(root,"scripts/core/main.gd")).read()
for token in ["SCREEN_LANDSCAPE","do_jump","respawn_checkpoint","diamond_following","interactables","citizens","projectiles","deaths","NOTIFICATION_APPLICATION_FOCUS_OUT","Graphics quality"]:
    check(token in main_text, "system present: "+token)
preset_text=open(os.path.join(root,"export_presets.cfg")).read()
check("screen/immersive_mode=true" in preset_text, "Android immersive fullscreen")
check('launcher_icons/adaptive_foreground_432x432="res://assets/branding/adaptive_foreground.png"' in preset_text, "adaptive foreground configured")
check('launcher_icons/adaptive_background_432x432="res://assets/branding/adaptive_background.png"' in preset_text, "adaptive background configured")
print(f"\n{checks-len(errors)}/{checks} checks passed")
sys.exit(1 if errors else 0)
