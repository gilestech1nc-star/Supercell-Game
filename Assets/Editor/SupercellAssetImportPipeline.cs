#if UNITY_EDITOR
using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Animations;
using UnityEngine;
using Supercell.Dialogue;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Applies predictable mobile import settings to staged FBX/texture files and
    /// creates prefabs for the complete nine-character roster when the expected rigged FBX files are present.
    /// Does not download assets or fabricate missing models.
    /// </summary>
    public static class SupercellAssetImportPipeline
    {
        private const string CharacterFolder = "Assets/ThirdParty/Characters/GameReady";
        private const string PropFolder = "Assets/ThirdParty/Environment";
        private const string PrefabFolder = "Assets/Prefabs/Characters";

        [MenuItem("Tools/SUPERCELL/Import And Configure Staged Assets")]
        public static void ConfigureStagedAssets()
        {
            if (!AssetDatabase.IsValidFolder("Assets/ThirdParty"))
            {
                if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Asset Import",
                    "Run Tools > SUPERCELL > Prepare Asset Staging Folders first.", "OK");
                return;
            }

            int models = 0;
            int textures = 0;
            string[] modelGuids = AssetDatabase.FindAssets("t:Model",
                new[] { CharacterFolder, PropFolder, "Assets/ThirdParty/Environment/Architecture",
                    "Assets/ThirdParty/Environment/StreetProps" })
                .Select(AssetDatabase.GUIDToAssetPath)
                .Where(path => path.EndsWith(".fbx", StringComparison.OrdinalIgnoreCase))
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .OrderBy(path => path, StringComparer.OrdinalIgnoreCase)
                .Select(AssetDatabase.AssetPathToGUID)
                .ToArray();

            foreach (string guid in modelGuids)
            {
                string path = AssetDatabase.GUIDToAssetPath(guid);
                ModelImporter importer = AssetImporter.GetAtPath(path) as ModelImporter;
                if (importer == null) continue;

                bool character = path.StartsWith(CharacterFolder + "/", StringComparison.OrdinalIgnoreCase);
                importer.importCameras = false;
                importer.importLights = false;
                importer.importAnimation = character;
                importer.meshCompression = ModelImporterMeshCompression.Medium;
                importer.isReadable = false;

                if (character)
                {
                    importer.animationType = ModelImporterAnimationType.Human;
                    importer.avatarSetup = ModelImporterAvatarSetup.CreateFromThisModel;
                    importer.importBlendShapes = true;
                }
                else
                {
                    importer.animationType = ModelImporterAnimationType.None;
                    importer.importBlendShapes = false;
                }

                importer.SaveAndReimport();
                models++;
            }

            string[] textureGuids = AssetDatabase.FindAssets("t:Texture2D",
                new[] { "Assets/ThirdParty/Environment", "Assets/ThirdParty/Characters/GameReady" });
            foreach (string guid in textureGuids)
            {
                string path = AssetDatabase.GUIDToAssetPath(guid);
                TextureImporter importer = AssetImporter.GetAtPath(path) as TextureImporter;
                if (importer == null) continue;
                importer.maxTextureSize = Mathf.Min(importer.maxTextureSize, 2048);
                importer.textureCompression = TextureImporterCompression.Compressed;
                importer.mipmapEnabled = true;
                importer.SaveAndReimport();
                textures++;
            }

            AssetDatabase.Refresh();
            Debug.Log("[SUPERCELL] Import settings applied. Models: " + models + ", textures: " + textures +
                ". Review materials, normals, scale and licence records manually.");
            if (!Application.isBatchMode)
                EditorUtility.DisplayDialog("SUPERCELL Asset Import",
                    "Configured " + models + " model(s) and " + textures +
                    " texture(s). Character FBX files under Characters/GameReady were configured as Humanoid. Run Build Character Prefabs next.",
                    "OK");
        }

        [MenuItem("Tools/SUPERCELL/Build Character Prefabs")]
        public static void BuildCharacterPrefabs()
        {
            EnsureFolder("Assets", "Prefabs");
            EnsureFolder("Assets/Prefabs", "Characters");
            string[] roster = { "Emerson", "Diamond", "Lawrencia", "Mary-Ann", "Tony", "Patrick", "Patrice", "Hubert", "Harrison" };
            foreach (string characterName in roster) BuildCharacterPrefab(characterName);
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh(ImportAssetOptions.ForceSynchronousImport);
            string[] uniqueFound = roster
                .Select(name => PrefabFolder + "/" + name + ".prefab")
                .Where(path => AssetDatabase.LoadAssetAtPath<GameObject>(path) != null)
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .ToArray();
            Debug.Log("[SUPERCELL] CHARACTER PREFAB SUMMARY | Expected: 9 | Unique found: " +
                uniqueFound.Length + " | Names: " +
                string.Join(", ", uniqueFound.Select(path => Path.GetFileNameWithoutExtension(path)).ToArray()));
            if (Application.isBatchMode && uniqueFound.Length != roster.Length)
                throw new InvalidOperationException("Character prefab validation found " + uniqueFound.Length + " of " + roster.Length + " required unique prefabs.");
            string summary = "Character prefabs created: " + uniqueFound.Length + " of " + roster.Length + ".";
            if (uniqueFound.Length < roster.Length) summary += "\nPlace all nine roster FBX files in " + CharacterFolder + " and rerun import.";
            summary += "\nThe Blender generator supplies blocking Idle/Walk/Run/Jump/Pulse/Talk clips; this step builds a locomotion Blend Tree and Jump/Pulse trigger states when those clips are imported.";
            Debug.Log("[SUPERCELL] " + summary);
            if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Character Prefabs", summary, "OK");
        }

        private static int BuildCharacterPrefab(string characterName)
        {
            string modelPath = CharacterFolder + "/" + characterName + ".fbx";
            GameObject model = AssetDatabase.LoadAssetAtPath<GameObject>(modelPath);
            if (model == null)
            {
                Debug.LogWarning("[SUPERCELL] Missing character FBX: " + modelPath);
                return 0;
            }

            Avatar avatar = AssetDatabase.LoadAllAssetsAtPath(modelPath)
                .OfType<Avatar>().FirstOrDefault(candidate => candidate != null && candidate.isHuman);
            if (avatar == null)
            {
                Debug.LogError("[SUPERCELL] No valid Humanoid Avatar imported for " + characterName +
                    ". Check the FBX skeleton and Model Importer Avatar tab.");
                return 0;
            }

            GameObject instance = PrefabUtility.InstantiatePrefab(model) as GameObject;
            if (instance == null) return 0;
            instance.name = characterName;
            Animator animator = instance.GetComponent<Animator>();
            if (animator == null) animator = instance.AddComponent<Animator>();
            animator.avatar = avatar;
            animator.applyRootMotion = false;
            animator.cullingMode = AnimatorCullingMode.CullUpdateTransforms;
            AnimatorController controller = BuildAnimatorController(characterName, modelPath);
            if (controller != null)
                animator.runtimeAnimatorController = controller;
            else
                Debug.LogWarning("[SUPERCELL] No imported animation clips found for " + characterName +
                    ". The Humanoid model will remain in its bind pose until clips are supplied.");

            DialogueAnimationCue dialogueCue = instance.GetComponent<DialogueAnimationCue>();
            if (dialogueCue == null) dialogueCue = instance.AddComponent<DialogueAnimationCue>();
            SerializedObject cueSerialized = new SerializedObject(dialogueCue);
            cueSerialized.FindProperty("animator").objectReferenceValue = animator;
            cueSerialized.FindProperty("speakerId").stringValue = characterName.ToUpperInvariant();
            cueSerialized.ApplyModifiedPropertiesWithoutUndo();

            string prefabPath = PrefabFolder + "/" + characterName + ".prefab";
            PrefabUtility.SaveAsPrefabAsset(instance, prefabPath);
            UnityEngine.Object.DestroyImmediate(instance);
            Debug.Log("[SUPERCELL] Created " + prefabPath + " with Humanoid Avatar " + avatar.name);
            return 1;
        }

        private static AnimatorController BuildAnimatorController(string characterName, string modelPath)
        {
            AnimationClip[] clips = AssetDatabase.LoadAllAssetsAtPath(modelPath)
                .OfType<AnimationClip>()
                .Where(clip => clip != null && !clip.name.StartsWith("__preview__", StringComparison.OrdinalIgnoreCase))
                .ToArray();

            AnimationClip FindClip(string keyword)
            {
                return clips.FirstOrDefault(clip =>
                    clip.name.IndexOf(keyword, StringComparison.OrdinalIgnoreCase) >= 0);
            }

            AnimationClip idle = FindClip("Idle") ?? clips.FirstOrDefault();
            if (idle == null) return null;

            string folder = "Assets/Animation/Controllers";
            EnsureFolder("Assets", "Animation");
            EnsureFolder("Assets/Animation", "Controllers");
            string controllerPath = folder + "/" + characterName + ".controller";
            if (AssetDatabase.LoadAssetAtPath<AnimatorController>(controllerPath) != null)
                AssetDatabase.DeleteAsset(controllerPath);

            AnimatorController controller = AnimatorController.CreateAnimatorControllerAtPath(controllerPath);
            controller.AddParameter("MoveSpeed", AnimatorControllerParameterType.Float);
            controller.AddParameter("IsGrounded", AnimatorControllerParameterType.Bool);
            controller.AddParameter("IsSprinting", AnimatorControllerParameterType.Bool);
            controller.AddParameter("Jump", AnimatorControllerParameterType.Trigger);
            controller.AddParameter("Pulse", AnimatorControllerParameterType.Trigger);
            controller.AddParameter("Talk", AnimatorControllerParameterType.Trigger);

            BlendTree locomotion = new BlendTree
            {
                name = characterName + "_Locomotion",
                blendType = BlendTreeType.Simple1D,
                blendParameter = "MoveSpeed",
                useAutomaticThresholds = false
            };
            locomotion.AddChild(idle, 0f);
            AnimationClip walk = FindClip("Walk");
            AnimationClip run = FindClip("Run");
            if (walk != null) locomotion.AddChild(walk, 0.4f);
            if (run != null) locomotion.AddChild(run, 1f);
            AssetDatabase.AddObjectToAsset(locomotion, controller);

            AnimatorStateMachine stateMachine = controller.layers[0].stateMachine;
            AnimatorState locomotionState = stateMachine.defaultState;
            if (locomotionState == null) locomotionState = stateMachine.AddState("Locomotion");
            locomotionState.name = "Locomotion";
            locomotionState.motion = locomotion;
            stateMachine.defaultState = locomotionState;

            AddActionState(stateMachine, locomotionState, FindClip("Jump"), "Jump", "Jump");
            AddActionState(stateMachine, locomotionState, FindClip("Pulse"), "Pulse", "Pulse");
            AddActionState(stateMachine, locomotionState, FindClip("Talk"), "Talk", "Talk");

            EditorUtility.SetDirty(controller);
            AssetDatabase.SaveAssets();
            Debug.Log("[SUPERCELL] Created " + controllerPath + " from " + clips.Length +
                " imported animation clip(s).");
            return controller;
        }

        private static void AddActionState(AnimatorStateMachine machine, AnimatorState locomotion,
            AnimationClip clip, string stateName, string triggerName)
        {
            if (clip == null) return;
            AnimatorState actionState = machine.AddState(stateName);
            actionState.motion = clip;
            AnimatorStateTransition enter = locomotion.AddTransition(actionState);
            enter.hasExitTime = false;
            enter.duration = 0.08f;
            enter.AddCondition(AnimatorConditionMode.If, 0f, triggerName);

            AnimatorStateTransition exit = actionState.AddTransition(locomotion);
            exit.hasExitTime = true;
            exit.exitTime = 0.9f;
            exit.duration = 0.08f;
        }

        private static readonly string[] ExpectedEnvironmentProps =
        {
            "Calder_Kiosk_07", "Calder_Planter", "Calder_Rooftop_AC",
            "Calder_Streetlight", "Calder_Transit_Bench", "Calder_Water_Tank"
        };

        [MenuItem("Tools/SUPERCELL/Build Environment Prop Prefabs")]
        public static void BuildEnvironmentPropPrefabs()
        {
            EnsureFolder("Assets", "Prefabs");
            EnsureFolder("Assets/Prefabs", "Environment");
            string sourceFolder = PropFolder + "/StreetProps";

            foreach (string name in ExpectedEnvironmentProps)
            {
                string modelPath = sourceFolder + "/" + name + ".fbx";
                string prefabPath = "Assets/Prefabs/Environment/" + name + ".prefab";
                GameObject model = AssetDatabase.LoadAssetAtPath<GameObject>(modelPath);
                if (model == null)
                {
                    Debug.LogError("[SUPERCELL] Missing required environment FBX: " + modelPath);
                    continue;
                }

                // Deterministic destination: reruns replace the same prefab rather than adding duplicates.
                GameObject instance = PrefabUtility.InstantiatePrefab(model) as GameObject;
                if (instance == null)
                {
                    Debug.LogError("[SUPERCELL] Could not instantiate environment model: " + modelPath);
                    continue;
                }

                try
                {
                    instance.name = name;
                    GameObject saved = PrefabUtility.SaveAsPrefabAsset(instance, prefabPath);
                    if (saved == null || AssetDatabase.LoadAssetAtPath<GameObject>(prefabPath) == null)
                        Debug.LogError("[SUPERCELL] Prefab save verification failed: " + prefabPath);
                }
                finally
                {
                    UnityEngine.Object.DestroyImmediate(instance);
                }
            }

            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh(ImportAssetOptions.ForceSynchronousImport);
            string[] uniqueFound = ExpectedEnvironmentProps
                .Select(name => "Assets/Prefabs/Environment/" + name + ".prefab")
                .Where(path => AssetDatabase.LoadAssetAtPath<GameObject>(path) != null)
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .OrderBy(path => path, StringComparer.OrdinalIgnoreCase)
                .ToArray();

            Debug.Log("[SUPERCELL] ENVIRONMENT PREFAB SUMMARY | Expected: 6 | Unique found: " +
                uniqueFound.Length + " | Names: " +
                string.Join(", ", uniqueFound.Select(path => Path.GetFileNameWithoutExtension(path)).ToArray()));
            foreach (string name in ExpectedEnvironmentProps)
            {
                string prefabPath = "Assets/Prefabs/Environment/" + name + ".prefab";
                if (AssetDatabase.LoadAssetAtPath<GameObject>(prefabPath) != null)
                    Debug.Log("[SUPERCELL] PASS: " + name + " prefab exists at " + prefabPath);
                else
                    Debug.LogError("[SUPERCELL] FAIL: " + name + " prefab missing at " + prefabPath);
            }

            int missing = ExpectedEnvironmentProps.Count(name =>
                AssetDatabase.LoadAssetAtPath<GameObject>("Assets/Prefabs/Environment/" + name + ".prefab") == null);
            if (Application.isBatchMode && missing > 0)
                throw new InvalidOperationException("Environment prefab validation failed: " + missing + " of 6 required unique prefabs are missing.");

            Debug.Log("[SUPERCELL] Environment prefab generation complete. Expected: 6 | Unique found: " +
                uniqueFound.Length + " | Duplicate import events are ignored.");
            if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Environment Prefabs",
                "Expected: 6\nUnique found: " + uniqueFound.Length + "\n" +
                string.Join("\n", ExpectedEnvironmentProps) +
                "\n\nOnly the six named FBX sources are used; OBJ sidecars are excluded.",
                "OK");
        }

        [MenuItem("Tools/SUPERCELL/Validate Environment Prop Imports")]
        public static void ValidateEnvironmentPropImports()
        {
            int errors = 0;
            string[] found = ExpectedEnvironmentProps
                .Where(name => AssetDatabase.LoadAssetAtPath<GameObject>(PropFolder + "/StreetProps/" + name + ".fbx") != null &&
                    AssetDatabase.LoadAssetAtPath<GameObject>("Assets/Prefabs/Environment/" + name + ".prefab") != null)
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .OrderBy(name => name, StringComparer.OrdinalIgnoreCase)
                .ToArray();

            Debug.Log("[SUPERCELL] ENVIRONMENT IMPORT VALIDATION | Expected: 6 | Unique found: " +
                found.Length + " | Names: " + string.Join(", ", found));
            foreach (string name in ExpectedEnvironmentProps)
            {
                string modelPath = PropFolder + "/StreetProps/" + name + ".fbx";
                string prefabPath = "Assets/Prefabs/Environment/" + name + ".prefab";
                Check(AssetDatabase.LoadAssetAtPath<GameObject>(modelPath) != null,
                    name + " FBX model imported.", ref errors);
                Check(AssetDatabase.LoadAssetAtPath<GameObject>(prefabPath) != null,
                    name + " prefab generated.", ref errors);
            }

            string result = errors == 0
                ? "All six named environment FBX models and unique prefabs passed structural checks. OBJ sidecars and repeated import callbacks are excluded."
                : errors + " required environment asset issue(s) found. Review the named PASS/FAIL entries.";
            Debug.Log("[SUPERCELL] " + result);
            if (Application.isBatchMode && errors > 0) throw new InvalidOperationException(result);
            if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Environment Import Validation", result, "OK");
        }

        [MenuItem("Tools/SUPERCELL/Validate Character Imports")]
        public static void ValidateCharacterImports()
        {
            int errors = 0;
            foreach (string name in new[] { "Emerson", "Diamond", "Lawrencia", "Mary-Ann", "Tony", "Patrick", "Patrice", "Hubert", "Harrison" })
            {
                string modelPath = CharacterFolder + "/" + name + ".fbx";
                string prefabPath = PrefabFolder + "/" + name + ".prefab";
                GameObject model = AssetDatabase.LoadAssetAtPath<GameObject>(modelPath);
                GameObject prefab = AssetDatabase.LoadAssetAtPath<GameObject>(prefabPath);
                bool avatarValid = model != null && AssetDatabase.LoadAllAssetsAtPath(modelPath)
                    .OfType<Avatar>().Any(a => a != null && a.isHuman);
                Check(model != null, name + " FBX imported.", ref errors);
                Check(avatarValid, name + " has a valid Humanoid Avatar.", ref errors);
                Check(prefab != null, name + " prefab exists.", ref errors);
                if (prefab != null)
                {
                    Animator animator = prefab.GetComponentInChildren<Animator>(true);
                    Check(animator != null, name + " prefab contains an Animator.", ref errors);
                    if (animator != null)
                    {
                        Check(animator.avatar != null && animator.avatar.isHuman,
                            name + " prefab Animator has a Humanoid Avatar.", ref errors);
                        Check(animator.runtimeAnimatorController != null,
                            name + " prefab has a generated Animator Controller.", ref errors);
                    }
                    Check(prefab.GetComponent<DialogueAnimationCue>() != null,
                        name + " prefab has dialogue animation cues.", ref errors);
                }

                bool hasTalkClip = model != null && AssetDatabase.LoadAllAssetsAtPath(modelPath)
                    .OfType<AnimationClip>().Any(clip =>
                        clip.name.IndexOf("Talk", StringComparison.OrdinalIgnoreCase) >= 0);
                Check(hasTalkClip, name + " imported a Talk animation clip.", ref errors);
            }

            string result = errors == 0
                ? "All nine roster character imports and prefabs passed structural checks. Animation and visual review are still required."
                : errors + " issue(s) found. Review the Console and import settings.";
            Debug.Log("[SUPERCELL] " + result);
            if (Application.isBatchMode && errors > 0) throw new System.InvalidOperationException(result);
            if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Character Import Validation", result, "OK");
        }

        private static void EnsureFolder(string parent, string child)
        {
            string path = parent + "/" + child;
            if (!AssetDatabase.IsValidFolder(path)) AssetDatabase.CreateFolder(parent, child);
        }

        private static void Check(bool condition, string message, ref int errors)
        {
            if (condition) Debug.Log("[SUPERCELL] PASS: " + message);
            else { Debug.LogError("[SUPERCELL] FAIL: " + message); errors++; }
        }
    }
}
#endif
