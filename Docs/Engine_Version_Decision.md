# Engine Version Decision — SUPERCELL

## Locked engine baseline

- **Unity Editor:** Unity 6.7 LTS
- **Editor revision:** 6000.6.12f1
- **Render pipeline:** Universal Render Pipeline (URP)
- **Primary platform:** Android
- **Orientation:** Landscape
- **Scripting:** C#
- **First milestone:** Offline single-player vertical slice

Unity identifies 6.7 as an LTS release with two years of regular bug-fix patches and critical platform updates. The official Unity archive lists 6000.6.12f1 as a December 2026 editor release. This is the chosen reproducible baseline for the project, rather than changing editor versions during early implementation.

Official references:
- Unity 6.7 LTS announcement: https://unity.com/blog/unity-6.7-lts-is-now-available
- Unity 6000.6.12f1 release notes: https://unity.com/releases/editor/whats-new/6000.6.12f1
- Unity release support: https://unity.com/releases/unity-6/support

## Required editor modules

Install through Unity Hub:
- Android Build Support
- Android SDK & NDK Tools
- OpenJDK

Install the matching Windows editor revision on the development PC. Keep the editor and Android modules on the same Unity revision.

## Package policy

Use the URP package version recommended by the Package Manager for the selected editor revision. Do not paste a package version from a different Unity release into the manifest. Commit the resolved `Packages/manifest.json` and `Packages/packages-lock.json` after Unity has generated them.

## Project configuration

- Android minimum API level: select after checking target-device support.
- Scripting backend: IL2CPP for release builds.
- Architecture: ARM64 for release; ARMv7 only if the supported-device policy requires it.
- Landscape orientation.
- Optimized frame pacing enabled where validated.
- Configure Low, Balanced and High quality levels explicitly.
- Use a development build for profiling, then a non-development release build for final validation.

## Why the project skeleton is not fabricated here

Unity generates important project settings, package locks, graphics assets and GUID-linked scene/prefab metadata. Hand-authoring these without running the selected Editor can create a repository that looks complete but does not open reliably. The repository therefore locks the engine baseline and keeps the generated project files pending actual Editor initialization.

## First editor initialization checklist

1. Create/open the Unity 6.7 LTS project with URP.
2. Confirm Package Manager resolves URP and Input/UI dependencies.
3. Copy the repository's `Assets/Scripts` and `Docs` into the Unity project.
4. Open the project and resolve all compile errors before creating scenes.
5. Save the generated project files and package lock back to GitHub.
6. Build an empty Android development APK to verify the toolchain before adding the full scene.
