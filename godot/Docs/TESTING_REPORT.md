# Testing Report

## Actually run in this environment
- Repository inspection: public repo, main branch, README production truth reviewed.
- Static project validation: `python3 tests/validate_project.py .` -> **82/82 checks passed**.
  Covers required files/scenes/scripts/assets/docs, 5 chapters with intro/objectives/outro,
  5 characters, all objective types (talk/collect/echo/defeat/reach/boss), no Unity C# in GDScript,
  balanced parentheses, tab indentation, every `res://` resource exists, all 12 audio files exist,
  Android package ID + arm64, main scene configured.
- Campaign logic simulation: every collect objective count <= collectibles spawned,
  every defeat count <= enemies spawned, boss only in Chapters 4 and 5 -> **CAMPAIGN_LOGIC_OK**.
  Chapter objective counts: 5, 4, 4, 4, 4.
- Asset checks: character PNGs have transparent backgrounds; Calder environment 1280x720;
  12 original WAV files generated (menu music 13.33s, gameplay music 9.23s, rain 4s, 9 SFX/stingers).
- Button hitbox audit: menu/chapter/settings/pause/complete/game-over/choice/ending rects
  checked against drawn rects; complete and ending mismatches found and fixed.
- Indentation audit: main.gd space indentation found by validator and converted to tabs.

## Not run, and not claimed
- Godot editor import / GDScript compiler: no Godot binary in this environment.
- Play Mode gameplay, save/load on device, UI navigation on hardware.
- Android APK/AAB export, installation, performance/thermal profiling: no export templates,
  Android SDK signing setup, keystore, or physical device here.
- GitHub push: no authenticated GitHub access in this environment.

## Required acceptance pass before release
1. Open in Godot 4.3+, confirm zero parser/import errors.
2. Play all 5 chapters start to ending on desktop and Android.
3. Force-stop mid-campaign, relaunch, Continue; corrupt save test.
4. Export debug APK, install with adb, test touch controls and audio.
5. Profile on a mid-range Android phone; target stable 30 FPS minimum.
6. Sign release AAB, internal testing track, trademark clearance for the title.

## Final development pass
- Landscape root cause fixed again after sync rollback: orientation="Landscape",
  runtime SCREEN_LANDSCAPE, stretch aspect keep, no double input emulation.
- Added: jump/dodge, checkpoints/respawn, Diamond follow/zap, citizens, interactive
  props, ECHO hints, ranged Sentinels + projectiles, enemy alert/death sounds,
  footsteps, defeat animation, combat/interact animation timers, graphics quality
  setting (rain/neon/lightning scaling), focus-loss auto-pause, chapter identity
  environments (laundry lines, market stalls, transit train, vault ring/servers,
  rooftop relay), fade transitions, dialogue letterbox.
- Build tool audit in this environment: godot MISSING, adb MISSING, sdkmanager
  MISSING, gradle MISSING, apksigner MISSING, zipalign MISSING, javac MISSING;
  java and keytool present only. Therefore no APK was compiled here and none is faked.
