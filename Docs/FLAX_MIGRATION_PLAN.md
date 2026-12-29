# SUPERCELL — Flax Engine Migration Spike

## Decision

The team is evaluating **Flax Engine** as the replacement engine for SUPERCELL. This work is isolated on the `flax-migration-spike` branch. The existing Unity project on `main` remains unchanged and is the recovery point.

## Why Flax

- Modern 3D engine with C# and C++ scripting.
- Android is a documented build target.
- The engine has a headless Game Cooker workflow suitable for cloud CI.
- The editor and engine source are available publicly.

Official references:
- https://flaxengine.com/
- https://docs.flaxengine.com/manual/platforms/android.html
- https://docs.flaxengine.com/manual/editor/advanced/command-line-access.html
- https://docs.flaxengine.com/manual/editor/flax-build/index.html
- https://flaxengine.com/licensing/

## Important migration facts

This is a **port**, not a one-click Unity conversion.

Portable candidates from the Unity repository:
- Character and environment FBX source assets.
- SVG brand artwork.
- Original design notes and game requirements.
- Audio source assets, where present and in reusable formats.

Must be recreated or rewritten for Flax:
- Unity scenes, prefabs, materials and shaders.
- Unity-specific Editor automation and import pipelines.
- MonoBehaviours and other scripts that depend on Unity APIs.
- Input, UI, animation controllers, lighting and scene setup.

Do not delete or modify the Unity project while this spike is underway.

## Cloud build direction

Preferred first cloud CI host: **GitHub Actions**, using a hosted Linux runner. Flax documents headless command-line builds and supports Android on Linux. A cloud build will need a compatible Flax Editor distribution plus Android SDK, Android NDK, Java, and the .NET Android workload.

A manual GitHub Actions smoke-test workflow has been added at `.github/workflows/flax-android-smoke.yml`. It targets Ubuntu 24.04, downloads the official Flax Linux Editor and Android platform tools, installs Java/.NET/Android SDK components, creates a clean project, and attempts an Android ARM64 cook. It uploads an APK only if one is actually produced.

The workflow is intentionally manual. The Flax Android platform-tools archive URL follows the package layout documented by Flax community guidance, so the first run must verify that the current package is available. If the download or cooker command differs for this release, the workflow should fail with logs rather than pretending the APK exists. No third-party container image or user secret is required for this smoke test.

Official Android setup requirements:
- Android SDK
- Android NDK
- Java
- .NET Android workload

Flax documents headless builds using the Editor executable and a build configuration. The current smoke-test command is `-build "Development.Android ARM64"`; its validity is one of the items the smoke test must prove.

## Licensing checkpoint

Flax's published license allows free educational/non-commercial use. Its published revenue-share terms currently describe a 4% royalty on earnings above US$250,000 per calendar quarter. Re-check the current EULA before commercial release or accepting revenue.

## Migration sequence

1. Preserve Unity `main`; work only on this branch.
2. Confirm a supported Flax release and download/distribution route.
3. Create a minimal Flax Android test project.
4. Prove a headless Linux cloud build and archive the resulting test artifact.
5. Establish project structure and mobile rendering settings.
6. Port one representative environment and one character asset.
7. Rebuild the Calder vertical slice in Flax.
8. Port gameplay systems incrementally, validating each stage.
9. Only consider retiring Unity after the Flax build and playable test are verified.

## Current status

- [x] Isolated migration branch created from the current Unity `main`.
- [x] Engine and Android/cloud-build feasibility researched.
- [ ] Flax project created.
- [x] GitHub Actions Android smoke-test workflow committed (not yet run).
- [ ] Gameplay and scene port started.
- [ ] Android package produced and installed/tested.

No Flax project or Android package has been built yet. Before the first workflow run, a parent or guardian should review and approve Flax's EULA. The workflow has a guardian-approval confirmation input and will skip the job unless it is set to yes.
