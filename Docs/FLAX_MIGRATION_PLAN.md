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

The exact runner image, Flax version, Android toolchain versions, and build command must be proven by a small smoke-test project before attempting the full game port. Do not add third-party container images or secrets until their provenance and requirements have been checked.

Official Android setup requirements:
- Android SDK
- Android NDK
- Java
- .NET Android workload

Flax documents headless builds using the Editor executable and a build configuration. The final Android build command must be confirmed against the selected Flax release and project configuration.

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
- [ ] GitHub Actions Android smoke test configured and passed.
- [ ] Gameplay and scene port started.
- [ ] Android package produced and installed/tested.

No Flax project or Android package has been built yet.
