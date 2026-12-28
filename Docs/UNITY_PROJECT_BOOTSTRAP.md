# SUPERCELL Unity project bootstrap

The repository now includes the minimum Unity project markers (ProjectSettings/ProjectVersion.txt and Packages/manifest.json) so Unity Hub can recognise the repository as a Unity project instead of an Assets-only source repository.

## Open the project

1. Clone or download the repository to a Windows folder.
2. In Unity Hub, choose Add and select the repository root (the folder containing Assets, Packages and ProjectSettings).
3. Open it with Unity 6000.6.12f1. Allow the first import and package resolution to finish.
4. In the Project window, verify that scripts under Assets/Editor compile without errors.
5. Extract the generated asset artifact. Copy the contents of its UnityImport folder into this project's root, merging Assets.
6. Wait for the FBX import to finish.
7. Run these menu commands in order:
   - Tools > SUPERCELL > Import And Configure Staged Assets
   - Tools > SUPERCELL > Build Character Prefabs
   - Tools > SUPERCELL > Build Environment Prop Prefabs
   - Tools > SUPERCELL > Build Main Menu
   - Tools > SUPERCELL > Build Calder Vertical Slice
   - Open Assets/Scenes/Calder_Vertical_Slice.unity
   - Tools > SUPERCELL > Build Calder District Art Pass
   - Tools > SUPERCELL > Validate Character Imports
   - Tools > SUPERCELL > Validate Environment Prop Imports
   - Tools > SUPERCELL > Validate Calder Vertical Slice
   - Tools > SUPERCELL > Configure Android Build Scenes
8. Run Tools > SUPERCELL > Apply Project Settings.
9. Only after all Editor validation succeeds, choose Tools > SUPERCELL > Build Android Development APK.

## Important scope and test status

- The repository's Editor scripts are authored for Unity 6.7 LTS, but the Unity Editor has not yet run against this repository in this environment.
- The manifest pins the Unity UI package. Unity may resolve other built-in packages according to the selected Editor.
- URP must be installed/assigned using the package version recommended by the exact Unity 6000.6 Editor. Do not force a mismatched URP version from an older Unity release.
- The Blender FBX exports have passed Blender round-trip validation. That does not prove Unity Humanoid Avatar validity, imported materials, animation playback, scene visuals or Android runtime performance.
- The opening mission currently uses Emerson and Diamond. The other roster members have generated prefabs for later story content; they are not all placed into the opening scene.
- This bootstrap does not claim a compiled project, successful Play Mode test or APK. Those require Unity Editor execution.
