# SUPERCELL cloud production workflow

The repository now has two separate automation layers:

- **SUPERCELL Source Checks** runs lightweight Python/JSON/C# structure checks on relevant source changes. It does not compile C#.
- **SUPERCELL Cloud Unity Production** runs a real Unity Editor in a GitHub-hosted cloud worker, imports the verified Blender asset artifact, generates prefabs and scenes, runs Unity structural validation and Play Mode tests, and builds an Android development APK.

The Unity workflow is manually triggered to avoid spending hosted runner minutes until the Unity Personal licence secrets are configured. Follow [UNITY_CLOUD_BUILD_SETUP.md](UNITY_CLOUD_BUILD_SETUP.md) for the one-time setup.

The cloud Unity job uses the latest successful `supercell-blender-assets` artifact from the Blender workflow. This avoids regenerating the same models twice and makes the Unity job independent of transient Blender download availability.

A successful cloud run is the first evidence of real Unity compilation, Play Mode scene loading and Android APK generation. It is still not a substitute for checking graphics, touch controls, frame rate, sound and compatibility on physical Android devices.
