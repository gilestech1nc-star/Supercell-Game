# SUPERCELL cloud Unity production

The cloud workflow is `.github/workflows/unity-cloud-production.yml`. It is manually triggered so that it does not consume GitHub Actions minutes until the Unity license is configured.

## What the workflow does

1. Runs repository source checks.
2. Downloads the latest successful Blender artifact, containing the nine character FBXs and six environment prop FBXs, then stages those files in the Unity project.
3. Round-trip validates the generated assets and stages them in the Unity project.
4. Starts the matching Unity Editor in a cloud worker through GameCI.
5. Imports the models, creates all character and prop prefabs, generates the main menu and Calder scene, applies the district art pass, and runs structural validators.
6. Runs Unity Play Mode smoke tests for both generated scenes.
7. Builds an Android development APK and uploads the APK plus test evidence as a GitHub Actions artifact.

The Unity project version is read from `ProjectSettings/ProjectVersion.txt`. GameCI's Builder and Test Runner run the Unity Editor in cloud workers. See the [GameCI Builder documentation](https://game.ci/docs/github/builder/) and [Test Runner documentation](https://game.ci/docs/github/test-runner/).

## One-time Unity Personal activation

A Unity Personal licence cannot be activated by a password alone. GameCI requires a Personal licence file created through Unity Hub, plus the Unity account email and password. The licence file is normally named `Unity_lic.ulf`.

1. On a computer where Unity Hub is available, sign in to the Unity account that owns this project.
2. In Unity Hub, open Preferences/Settings > Licenses and add/activate a free Unity Personal licence. Ensure a `.ulf` licence file is actually created.
3. Open the SUPERCELL GitHub repository, then Settings > Secrets and variables > Actions.
4. Add these three repository secrets:
   - `UNITY_LICENSE`: the complete contents of the `.ulf` licence file.
   - `UNITY_EMAIL`: the email address for the Unity account.
   - `UNITY_PASSWORD`: the Unity account password.
5. Never commit the licence file or password into the repository, and never send them in ChatGPT messages. Use GitHub's secret fields only.
6. Run Actions > SUPERCELL Cloud Unity Production > Run workflow.

GameCI's Personal activation instructions: https://game.ci/docs/github/activation/

If Unity Hub is not available on any computer, Unity Personal activation is the blocker: Unity's current documentation says Unity Hub is the supported activation route for Personal licences. Do not substitute a shared or unauthorised licence.

## What a successful run proves

- Unity imported the staged FBX files and created the expected prefabs.
- Editor scripts compiled sufficiently for the pipeline to execute.
- Scene structural validators passed.
- The Play Mode smoke test loaded both scenes and found their essential runtime objects.
- Unity produced an Android development APK.

It does **not** prove final visual quality, touch-control feel, sustained frame rate, audio mix, or compatibility across physical Android devices. Those still require visual review and device testing. A development APK is not a signed public release.

## Cost and privacy

The workflow uses GitHub-hosted Actions and the free GameCI Unity actions. GitHub usage limits still apply. The Unity Personal licence and credentials are supplied only as GitHub Actions secrets; they are not stored in source files or printed by this workflow.


## Local Windows development route

If Unity Hub and the matching Editor are available on a Windows development computer, the project can also be opened locally:

1. Download the repository from GitHub and extract it to a normal folder.
2. In Unity Hub, choose **Add** and select the extracted project folder.
3. Open it with Editor revision `6000.6.12f1`. Let Unity resolve the packages before changing files.
4. If using the generated character/prop models locally, download the `supercell-blender-assets` artifact from the repository's Actions page and copy the contents of `UnityImport/Assets/ThirdParty/Characters/GameReady` and `UnityImport/Assets/ThirdParty/Environment/StreetProps` into the matching folders in the Unity project.
5. Resolve all compiler errors before using the Tools > SUPERCELL scene-building commands.
6. Generate and validate the menu and Calder scenes, then run Play Mode tests and build an Android development APK.

Do not download the Unity Editor or Android modules repeatedly if the connection is unstable. First check whether the exact Editor revision or Android Build Support is already installed in Unity Hub. The project has not yet passed a real Editor compile or device test.
