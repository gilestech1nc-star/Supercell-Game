#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using Supercell.Gameplay;
using Supercell.Dialogue;
using Supercell.Interaction;
using Supercell.Abilities;
using Supercell.Save;
using Supercell.UI;
using GilesTech.Supercell.Player;
using GilesTech.Supercell.Input;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Generates a playable greybox scene using built-in primitives and the project's runtime scripts.
    /// Run from Tools/SUPERCELL/Build Calder Vertical Slice.
    /// </summary>
    public static class CalderVerticalSliceBuilder
    {
        private const string SceneFolder = "Assets/Scenes";
        private const string ScenePath = SceneFolder + "/Calder_Vertical_Slice.unity";
        private const string DialogueFolder = "Assets/GameData/Dialogue";
        private const string DialoguePath = DialogueFolder + "/Dialogue_Diamond_First_Meeting.asset";

        [MenuItem("Tools/SUPERCELL/Build Calder Vertical Slice")]
        public static void Build()
        {
            if (!Application.isBatchMode && !EditorUtility.DisplayDialog(
                "Build Calder Vertical Slice",
                "This creates or replaces the generated Calder_Vertical_Slice scene and its sample dialogue asset. Continue?",
                "Build Scene", "Cancel"))
                return;

            EnsureFolder("Assets", "Scenes");
            EnsureFolder("Assets", "GameData");
            EnsureFolder("Assets/GameData", "Dialogue");

            DialogueSequence dialogue = CreateDialogueAsset();
            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

            CreateLighting();
            CreateWorld();
            MissionManager mission = CreateMission();
            GameObject player = CreatePlayer();
            CreateCamera(player.transform);
            CreateMissionTriggers(mission);
            CreateDiamond(dialogue, mission);
            CreateSignalClue(mission);
            CreateMemoryEcho();
            CreateChargeCache();
            CreateCheckpoint(player.transform, mission);
            CreateGameplayUI(mission);

            EditorSceneManager.MarkSceneDirty(scene);
            EditorSceneManager.SaveScene(scene, ScenePath);
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();

            if (!Application.isBatchMode) EditorUtility.DisplayDialog(
                "Calder Greybox Created",
                "The generated scene is saved at " + ScenePath +
                "\n\nOpen it and press Play. This is a greybox using primitive placeholder geometry; replace it with final art and validate controls on an Android device.",
                "Open Scene");

            EditorSceneManager.OpenScene(ScenePath, OpenSceneMode.Single);
            Selection.activeObject = AssetDatabase.LoadAssetAtPath<SceneAsset>(ScenePath);
        }

        private static void EnsureFolder(string parent, string child)
        {
            string path = parent + "/" + child;
            if (!AssetDatabase.IsValidFolder(path)) AssetDatabase.CreateFolder(parent, child);
        }

        private static DialogueSequence CreateDialogueAsset()
        {
            DialogueSequence asset = AssetDatabase.LoadAssetAtPath<DialogueSequence>(DialoguePath);
            if (asset == null)
            {
                asset = ScriptableObject.CreateInstance<DialogueSequence>();
                AssetDatabase.CreateAsset(asset, DialoguePath);
            }

            SerializedObject so = new SerializedObject(asset);
            so.FindProperty("sequenceId").stringValue = "emerson_diamond_first_meeting";
            SerializedProperty lines = so.FindProperty("lines");
            lines.arraySize = 5;
            SetLine(lines.GetArrayElementAtIndex(0), "DIAMOND", "You came. I wasn't sure you would.");
            SetLine(lines.GetArrayElementAtIndex(1), "EMERSON", "Your message said you found something about our families.");
            SetLine(lines.GetArrayElementAtIndex(2), "DIAMOND", "I did. And the records don't match what we were told.");
            SetLine(lines.GetArrayElementAtIndex(3), "EMERSON", "Then show me.");
            SetLine(lines.GetArrayElementAtIndex(4), "DIAMOND", "Look at the mark. It appeared after the signal.");
            so.ApplyModifiedPropertiesWithoutUndo();
            EditorUtility.SetDirty(asset);
            return asset;
        }

        private static void SetLine(SerializedProperty line, string speaker, string text)
        {
            line.FindPropertyRelative("speaker").stringValue = speaker;
            line.FindPropertyRelative("text").stringValue = text;
        }

        private static void CreateLighting()
        {
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = new Color(0.30f, 0.34f, 0.42f);
            RenderSettings.ambientIntensity = 0.8f;
            RenderSettings.fog = true;
            RenderSettings.fogColor = new Color(0.24f, 0.29f, 0.36f);
            RenderSettings.fogDensity = 0.008f;

            GameObject sunObject = new GameObject("Calder Directional Light");
            Light sun = sunObject.AddComponent<Light>();
            sun.type = LightType.Directional;
            sun.intensity = 1.15f;
            sun.color = new Color(1f, 0.82f, 0.68f);
            sunObject.transform.rotation = Quaternion.Euler(38f, -28f, 0f);
        }

        private static void CreateWorld()
        {
            Material ground = MakeMaterial("M_Greybox_Asphalt", new Color(0.13f, 0.16f, 0.20f));
            Material concrete = MakeMaterial("M_Greybox_Concrete", new Color(0.31f, 0.34f, 0.38f));
            Material dark = MakeMaterial("M_Greybox_Dark", new Color(0.075f, 0.09f, 0.12f));
            Material accent = MakeMaterial("M_Greybox_Signal_Cyan", new Color(0.05f, 0.75f, 1f), true);

            Cube("Street / Ground", new Vector3(0f, -0.25f, 15f), new Vector3(34f, 0.5f, 42f), ground);
            Cube("Apartment Interior Floor", new Vector3(0f, 0f, 0f), new Vector3(12f, 0.25f, 10f), concrete);
            Cube("Apartment Back Wall", new Vector3(0f, 1.8f, -5f), new Vector3(12f, 3.6f, 0.25f), dark);
            Cube("Apartment Left Wall", new Vector3(-6f, 1.8f, 0f), new Vector3(0.25f, 3.6f, 10f), dark);
            Cube("Apartment Right Wall", new Vector3(6f, 1.8f, 0f), new Vector3(0.25f, 3.6f, 10f), dark);
            Cube("Apartment Front Wall Left", new Vector3(-4.3f, 1.8f, 5f), new Vector3(3.4f, 3.6f, 0.25f), dark);
            Cube("Apartment Front Wall Right", new Vector3(4.3f, 1.8f, 5f), new Vector3(3.4f, 3.6f, 0.25f), dark);

            Cube("Courtyard Building A", new Vector3(-11f, 4f, 12f), new Vector3(8f, 8f, 8f), concrete);
            Cube("Courtyard Building B", new Vector3(12f, 5f, 21f), new Vector3(9f, 10f, 10f), dark);
            Cube("Transit Shelter Roof", new Vector3(1f, 3.2f, 27f), new Vector3(8f, 0.25f, 4f), dark);
            Cube("Transit Shelter Support L", new Vector3(-2.7f, 1.6f, 27f), new Vector3(0.2f, 3.2f, 0.2f), concrete);
            Cube("Transit Shelter Support R", new Vector3(4.7f, 1.6f, 27f), new Vector3(0.2f, 3.2f, 0.2f), concrete);

            for (int i = 0; i < 5; i++)
            {
                float x = -15f + i * 7.5f;
                Cube("Distant Calder Block " + (i + 1), new Vector3(x, 7f + (i % 2) * 2f, 39f),
                    new Vector3(5f, 14f + (i % 2) * 4f, 5f), i % 2 == 0 ? concrete : dark);
            }

            Sphere("Signal Marker Glow", new Vector3(0f, 2.4f, 18f), 0.35f, accent, false);

            // Calder identity landmark: a clean, readable district gateway framing the route.
            Cube("Calder Gateway Left", new Vector3(-5.2f, 2.2f, 15f), new Vector3(0.32f, 4.4f, 0.45f), dark);
            Cube("Calder Gateway Right", new Vector3(5.2f, 2.2f, 15f), new Vector3(0.32f, 4.4f, 0.45f), dark);
            Cube("Calder Gateway Header", new Vector3(0f, 4.25f, 15f), new Vector3(10.7f, 0.42f, 0.55f), dark);
            AddWorldLabel("Calder District 07", new Vector3(0f, 4.28f, 14.68f), 0.42f);

            // Signature cyan route pylons provide a repeatable visual language for the signal.
            CreateResonancePylon("Signal Pylon A", new Vector3(-4.1f, 1.65f, 12f), accent);
            CreateResonancePylon("Signal Pylon B", new Vector3(4.1f, 1.65f, 19.5f), accent);
            CreateResonancePylon("Signal Pylon C", new Vector3(-4.1f, 1.65f, 25f), accent);

            // A small pulse-reactive barrier introduces a readable environmental puzzle.
            CreateDestructibleBarrier();
            CreateResonanceSentinel();

            // Layered street lights and a raised transit line make the skyline read as Calder.
            Cube("Elevated Transit Beam", new Vector3(13f, 7.2f, 30f), new Vector3(0.7f, 0.55f, 28f), dark);
            for (int i = 0; i < 4; i++)
            {
                float z = 8f + i * 8f;
                Cylinder("Calder Street Light " + (i + 1), new Vector3(i % 2 == 0 ? -7.5f : 7.5f, 2.2f, z),
                    0.12f, 4.4f, accent);
            }
        }

        private static void CreateDestructibleBarrier()
        {
            Material intact = MakeMaterial("M_Calder_Barrier_Intact", new Color(0.24f, 0.30f, 0.36f));
            Material damaged = MakeMaterial("M_Calder_Barrier_Damaged", new Color(0.09f, 0.12f, 0.16f));
            GameObject barrier = Cube("Pulse-Responsive Barrier", new Vector3(5.5f, 0.95f, 22f),
                new Vector3(1.25f, 1.9f, 0.48f), intact);

            GameObject damagedState = Cube("Barrier Damaged State", Vector3.zero,
                new Vector3(1.1f, 1.55f, 0.35f), damaged);
            damagedState.transform.SetParent(barrier.transform, false);
            damagedState.transform.localPosition = new Vector3(0f, -0.12f, 0.04f);
            damagedState.transform.localRotation = Quaternion.Euler(0f, 0f, -8f);
            damagedState.GetComponent<Collider>().enabled = false;
            damagedState.SetActive(false);

            DestructibleEnvironmentProp prop = barrier.AddComponent<DestructibleEnvironmentProp>();
            SetObject(prop, "intactRenderer", barrier.GetComponent<Renderer>());
            SetObject(prop, "damagedVisual", damagedState);
            SetObject(prop, "blockingCollider", barrier.GetComponent<Collider>());
            SetInt(prop, "pulsesRequired", 2);
            SetBool(prop, "oneTimeBreak", true);
        }

        private static void CreateResonanceSentinel()
        {
            Material shell = MakeMaterial("M_Sentinel_Shell", new Color(0.08f, 0.20f, 0.29f), true);
            GameObject sentinel = Sphere("Resonance Sentinel", new Vector3(1.8f, 1.25f, 24f), 1.05f, shell, true);
            sentinel.AddComponent<ResonanceSentinel>();
            Light glow = sentinel.AddComponent<Light>();
            glow.color = new Color(0.08f, 0.72f, 1f);
            glow.intensity = 1.4f;
            glow.range = 5f;
            sentinel.GetComponent<Collider>().isTrigger = false;
        }

        private static void CreateResonancePylon(string name, Vector3 position, Material accent)
        {
            GameObject pylon = Cube(name, position, new Vector3(0.42f, 3.3f, 0.42f), accent);
            pylon.AddComponent<SupercellPulseReactiveProp>();
            Cube(name + " Base", position + new Vector3(0f, -1.35f, 0f),
                new Vector3(1.1f, 0.22f, 1.1f), MakeMaterial("M_Calder_Pylon_Base", new Color(0.035f, 0.055f, 0.075f)));
            GameObject cap = Sphere(name + " Signal Cap", position + new Vector3(0f, 1.8f, 0f), 0.48f, accent, false);
            cap.AddComponent<SupercellPulseReactiveProp>();
        }

        private static void AddWorldLabel(string value, Vector3 position, float size)
        {
            GameObject label = new GameObject("World Label — " + value);
            label.transform.position = position;
            label.transform.rotation = Quaternion.Euler(0f, 0f, 0f);
            TextMesh text = label.AddComponent<TextMesh>();
            text.text = value.ToUpperInvariant();
            text.characterSize = size;
            text.fontSize = 64;
            text.anchor = TextAnchor.MiddleCenter;
            text.alignment = TextAlignment.Center;
            text.color = new Color(0.35f, 0.9f, 1f);
        }

        private static GameObject Cylinder(string name, Vector3 position, float radius, float height, Material material)
        {
            GameObject go = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
            go.name = name;
            go.transform.position = position;
            go.transform.localScale = new Vector3(radius * 2f, height * 0.5f, radius * 2f);
            go.GetComponent<Renderer>().sharedMaterial = material;
            return go;
        }

        private static MissionManager CreateMission()
        {
            GameObject go = new GameObject("Mission Manager");
            MissionManager mission = go.AddComponent<MissionManager>();
            SerializedObject so = new SerializedObject(mission);
            so.FindProperty("missionTitle").stringValue = "MISSION 01 — FIND DIAMOND";
            SerializedProperty objectives = so.FindProperty("objectives");
            objectives.arraySize = 4;
            SetObjective(objectives.GetArrayElementAtIndex(0), "leave_home", "Leave the apartment");
            SetObjective(objectives.GetArrayElementAtIndex(1), "reach_signal", "Follow the signal");
            SetObjective(objectives.GetArrayElementAtIndex(2), "find_diamond", "Find Diamond");
            SetObjective(objectives.GetArrayElementAtIndex(3), "investigate_signal", "Investigate the disturbance");
            so.ApplyModifiedPropertiesWithoutUndo();
            return mission;
        }

        private static void SetObjective(SerializedProperty item, string id, string title)
        {
            item.FindPropertyRelative("id").stringValue = id;
            item.FindPropertyRelative("title").stringValue = title;
            item.FindPropertyRelative("requiredCount").intValue = 1;
            item.FindPropertyRelative("currentCount").intValue = 0;
        }

        private static GameObject CreatePlayer()
        {
            GameObject player = new GameObject("Emerson_PlayerRoot");
            player.tag = "Player";
            player.layer = LayerMask.NameToLayer("Ignore Raycast");
            player.transform.position = new Vector3(0f, 0.15f, 0f);

            CharacterController capsule = player.AddComponent<CharacterController>();
            capsule.height = 1.8f;
            capsule.radius = 0.32f;
            capsule.center = new Vector3(0f, 0.9f, 0f);
            capsule.stepOffset = 0.3f;
            capsule.slopeLimit = 45f;

            CreateCharacterVisual("Emerson", player.transform,
                MakeMaterial("M_Emerson_Greybox", new Color(0.2f, 0.55f, 0.72f)),
                new Vector3(0.55f, 0.9f, 0.4f));

            ThirdPersonPlayerController controller = player.AddComponent<ThirdPersonPlayerController>();
            SetObject(controller, "cameraTransform", null);
            player.AddComponent<PlayerAnimatorDriver>();
            player.AddComponent<MobileInputReset>();

            SupercellPulse pulse = player.AddComponent<SupercellPulse>();
            ResonanceCombatController combat = player.AddComponent<ResonanceCombatController>();
            GameObject shieldVisual = Sphere("Emerson Energy Shield Visual", player.transform.position + new Vector3(0f, 0.9f, 0f),
                2.2f, MakeMaterial("M_Emerson_Shield", new Color(0.08f, 0.72f, 1f), true), false);
            shieldVisual.transform.SetParent(player.transform, false);
            shieldVisual.transform.localPosition = new Vector3(0f, 0.9f, 0f);
            SetObject(combat, "shieldVisual", shieldVisual);
            shieldVisual.SetActive(false);
            SetFloat(pulse, "radius", 7f);
            SetFloat(pulse, "cooldown", 4f);
            SetFloat(pulse, "maximumCharge", 100f);
            SetFloat(pulse, "chargeCost", 25f);

            PlayerInteraction interaction = player.AddComponent<PlayerInteraction>();
            SetObject(interaction, "playerRoot", player.transform);
            SetFloat(interaction, "interactionRange", 3.2f);
            return player;
        }

        private static GameObject CreateCharacterVisual(string characterName, Transform parent,
            Material fallbackMaterial, Vector3 fallbackScale)
        {
            string prefabPath = "Assets/Prefabs/Characters/" + characterName + ".prefab";
            GameObject prefab = AssetDatabase.LoadAssetAtPath<GameObject>(prefabPath);
            if (prefab != null)
            {
                GameObject visual = PrefabUtility.InstantiatePrefab(prefab) as GameObject;
                if (visual != null)
                {
                    visual.name = characterName + "_Visual";
                    visual.transform.SetParent(parent, false);
                    visual.transform.localPosition = Vector3.zero;
                    visual.transform.localRotation = Quaternion.identity;
                    visual.transform.localScale = Vector3.one;
                    foreach (Collider childCollider in visual.GetComponentsInChildren<Collider>(true))
                        UnityEngine.Object.DestroyImmediate(childCollider);
                    Debug.Log("[SUPERCELL] Using imported " + characterName + " character prefab.");
                    return visual;
                }
            }

            GameObject placeholder = Capsule(characterName + " Placeholder Model", parent,
                new Vector3(0f, 0.9f, 0f), fallbackScale, fallbackMaterial);
            Collider placeholderCollider = placeholder.GetComponent<Collider>();
            if (placeholderCollider != null) placeholderCollider.enabled = false;
            Debug.LogWarning("[SUPERCELL] " + characterName + " prefab not found at " +
                prefabPath + ". Using the capsule fallback.");
            return placeholder;
        }

        private static void CreateCamera(Transform player)
        {
            GameObject cameraObject = new GameObject("Main Camera");
            cameraObject.tag = "MainCamera";
            Camera camera = cameraObject.AddComponent<Camera>();
            camera.fieldOfView = 62f;
            camera.nearClipPlane = 0.08f;
            camera.farClipPlane = 180f;
            cameraObject.AddComponent<AudioListener>();
            ThirdPersonCameraRig rig = cameraObject.AddComponent<ThirdPersonCameraRig>();
            rig.SetTarget(player);
            SetObject(rig, "target", player);
            SetLayerMask(rig, "collisionMask", ~(1 << LayerMask.NameToLayer("Ignore Raycast")));
            cameraObject.transform.position = player.position + new Vector3(0f, 2f, -4f);
        }

        private static void CreateMissionTriggers(MissionManager mission)
        {
            Trigger("Apartment Exit Objective", new Vector3(0f, 1f, 6.5f), new Vector3(3f, 2f, 1f), mission, "leave_home");
            Trigger("Signal Zone Objective", new Vector3(0f, 1f, 18f), new Vector3(7f, 2f, 7f), mission, "reach_signal");
        }

        private static void Trigger(string name, Vector3 position, Vector3 size, MissionManager mission, string objective)
        {
            GameObject go = new GameObject(name);
            go.transform.position = position;
            BoxCollider box = go.AddComponent<BoxCollider>();
            box.isTrigger = true;
            box.size = size;
            MissionObjectiveTrigger trigger = go.AddComponent<MissionObjectiveTrigger>();
            SetObject(trigger, "mission", mission);
            SetString(trigger, "objectiveId", objective);
        }

        private static void CreateDiamond(DialogueSequence dialogue, MissionManager mission)
        {
            Material diamondMaterial = MakeMaterial("M_Diamond_Greybox", new Color(0.62f, 0.35f, 0.82f));
            GameObject diamond = new GameObject("Diamond_NPC");
            diamond.transform.position = new Vector3(1f, 0.15f, 27f);
            CapsuleCollider bodyCollider = diamond.AddComponent<CapsuleCollider>();
            bodyCollider.height = 1.8f;
            bodyCollider.radius = 0.34f;
            bodyCollider.center = new Vector3(0f, 0.9f, 0f);
            CreateCharacterVisual("Diamond", diamond.transform, diamondMaterial, new Vector3(0.55f, 1f, 0.45f));
            InteractableTarget target = diamond.AddComponent<InteractableTarget>();
            SetObject(target, "dialogue", dialogue);
            SetString(target, "prompt", "TALK TO DIAMOND");
            SetString(target, "objectiveIdOnUse", "find_diamond");
            SetBool(target, "oneShot", true);
            SetBool(target, "requireObjectiveActive", true);
        }

        private static void CreateSignalClue(MissionManager mission)
        {
            Material hidden = MakeMaterial("M_Signal_Clue_Hidden", new Color(0.02f, 0.05f, 0.07f));
            Material glow = MakeMaterial("M_Signal_Clue_Revealed", new Color(0.1f, 0.8f, 1f), true);
            GameObject clue = Sphere("Reactive Signal Clue", new Vector3(0f, 1.3f, 19f), 0.42f, hidden, true);
            Renderer renderer = clue.GetComponent<Renderer>();
            renderer.enabled = false;
            SupercellReactiveObject reactive = clue.AddComponent<SupercellReactiveObject>();

            GameObject marker = Sphere("Signal Clue Revealed Marker", new Vector3(0f, 2.2f, 19f), 0.32f, glow, true);
            marker.SetActive(false);
            SetObject(reactive, "revealedMarker", marker);

            InteractableTarget target = marker.AddComponent<InteractableTarget>();
            SetString(target, "prompt", "INVESTIGATE SIGNAL");
            SetString(target, "objectiveIdOnUse", "investigate_signal");
            SetBool(target, "oneShot", true);
            SetBool(target, "requireObjectiveActive", true);
        }

        private static void CreateMemoryEcho()
        {
            GameObject anchor = new GameObject("Resonance Memory Echo — First Fragment");
            anchor.transform.position = new Vector3(0f, 1.45f, 20.4f);

            GameObject visualRoot = new GameObject("Hidden Memory Fragment Visual");
            visualRoot.transform.SetParent(anchor.transform, false);

            Material echoMaterial = MakeMaterial(
                "M_Resonance_Memory_Echo",
                new Color(0.12f, 0.82f, 1f),
                true);

            GameObject core = Sphere(
                "Memory Echo Core",
                Vector3.zero,
                0.38f,
                echoMaterial,
                false);
            core.transform.SetParent(visualRoot.transform, false);
            core.transform.localPosition = Vector3.zero;

            GameObject textObject = new GameObject("Memory Echo Caption");
            textObject.transform.SetParent(visualRoot.transform, false);
            textObject.transform.localPosition = new Vector3(0f, 0.85f, 0f);
            textObject.transform.localRotation = Quaternion.Euler(0f, 180f, 0f);
            TextMesh caption = textObject.AddComponent<TextMesh>();
            caption.text = "MEMORY TRACE 01\nTHE SIGNAL KNOWS US";
            caption.characterSize = 0.16f;
            caption.fontSize = 64;
            caption.anchor = TextAnchor.MiddleCenter;
            caption.alignment = TextAlignment.Center;
            caption.color = new Color(0.55f, 0.92f, 1f);

            // Pulse receivers are found by physics overlap; this trigger stays active while the visual is hidden.
            SphereCollider detection = anchor.AddComponent<SphereCollider>();
            detection.isTrigger = true;
            detection.radius = 0.9f;

            ResonanceMemoryEcho echo = anchor.AddComponent<ResonanceMemoryEcho>();
            SetObject(echo, "visualRoot", visualRoot);
        }

        private static void CreateChargeCache()
        {
            Material cacheMaterial = MakeMaterial("M_Supercell_Charge_Cache", new Color(0.08f, 0.85f, 1f), true);
            GameObject cache = Sphere("Supercell Charge Cache", new Vector3(0f, 0.85f, 22.5f), 0.7f, cacheMaterial, true);
            SphereCollider trigger = cache.GetComponent<SphereCollider>();
            trigger.isTrigger = true;
            SupercellChargePickup pickup = cache.AddComponent<SupercellChargePickup>();
            SetFloat(pickup, "chargeAmount", 25f);
        }

        private static void CreateCheckpoint(Transform player, MissionManager mission)
        {
            GameObject service = new GameObject("Checkpoint System");
            CheckpointSystem checkpoint = service.AddComponent<CheckpointSystem>();
            SetObject(checkpoint, "player", player);
            SetObject(checkpoint, "mission", mission);
            SetBool(checkpoint, "loadCheckpointOnStart", true);

            GameObject trigger = new GameObject("Checkpoint — Street Entrance");
            trigger.transform.position = new Vector3(0f, 1f, 9f);
            BoxCollider box = trigger.AddComponent<BoxCollider>();
            box.isTrigger = true;
            box.size = new Vector3(5f, 2f, 3f);

            GameObject respawn = new GameObject("Checkpoint Respawn Point");
            respawn.transform.position = new Vector3(0f, 0.15f, 9f);
            CheckpointTrigger checkpointTrigger = trigger.AddComponent<CheckpointTrigger>();
            SetObject(checkpointTrigger, "checkpointSystem", checkpoint);
            SetObject(checkpointTrigger, "respawnPoint", respawn.transform);
        }

        private static void CreateGameplayUI(MissionManager mission)
        {
            GameObject eventSystem = new GameObject("EventSystem");
            eventSystem.AddComponent<EventSystem>();
            eventSystem.AddComponent<StandaloneInputModule>();

            GameObject canvasObject = new GameObject("Gameplay Canvas", typeof(RectTransform), typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            Canvas canvas = canvasObject.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            CanvasScaler scaler = canvasObject.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1920f, 1080f);
            scaler.matchWidthOrHeight = 0.5f;

            Text title = MakeText(canvasObject.transform, "Mission Title", "MISSION 01 — FIND DIAMOND", 25, TextAnchor.UpperLeft,
                new Vector2(0f, 1f), new Vector2(0f, 1f), new Vector2(44f, -38f), new Vector2(620f, 45f));
            Text objective = MakeText(canvasObject.transform, "Mission Objective", "Leave the apartment", 22, TextAnchor.UpperLeft,
                new Vector2(0f, 1f), new Vector2(0f, 1f), new Vector2(44f, -82f), new Vector2(620f, 42f));
            Text progress = MakeText(canvasObject.transform, "Mission Progress", "00 / 04", 18, TextAnchor.UpperLeft,
                new Vector2(0f, 1f), new Vector2(0f, 1f), new Vector2(44f, -122f), new Vector2(220f, 32f));

            MissionHUD hud = canvasObject.AddComponent<MissionHUD>();
            SetObject(hud, "mission", mission);
            SetObject(hud, "missionTitleText", title);
            SetObject(hud, "objectiveText", objective);
            SetObject(hud, "progressText", progress);

            GameObject abilityPanel = new GameObject("Ability Charge HUD", typeof(RectTransform));
            abilityPanel.transform.SetParent(canvasObject.transform, false);
            RectTransform abilityRect = abilityPanel.GetComponent<RectTransform>();
            abilityRect.anchorMin = new Vector2(1f, 1f);
            abilityRect.anchorMax = new Vector2(1f, 1f);
            abilityRect.pivot = new Vector2(1f, 1f);
            abilityRect.anchoredPosition = new Vector2(-42f, -42f);
            abilityRect.sizeDelta = new Vector2(260f, 72f);
            Text abilityLabel = MakeText(abilityPanel.transform, "Ability Label", "SUPERCELL CHARGE", 16, TextAnchor.UpperRight,
                new Vector2(0f, 0.52f), new Vector2(1f, 1f), Vector2.zero, Vector2.zero);
            GameObject sliderObject = new GameObject("Charge Slider", typeof(RectTransform), typeof(Slider));
            sliderObject.transform.SetParent(abilityPanel.transform, false);
            RectTransform sliderRect = sliderObject.GetComponent<RectTransform>();
            sliderRect.anchorMin = new Vector2(0f, 0.22f);
            sliderRect.anchorMax = new Vector2(1f, 0.48f);
            sliderRect.offsetMin = Vector2.zero;
            sliderRect.offsetMax = Vector2.zero;
            Slider chargeSlider = sliderObject.GetComponent<Slider>();
            chargeSlider.minValue = 0f;
            chargeSlider.maxValue = 100f;
            chargeSlider.value = 100f;
            GameObject sliderBackground = MakeImage(sliderObject.transform, "Background", Vector2.zero, Vector2.one,
                Vector2.zero, Vector2.zero, new Color(0.04f, 0.09f, 0.13f, 0.95f));
            GameObject sliderFillArea = new GameObject("Fill Area", typeof(RectTransform));
            sliderFillArea.transform.SetParent(sliderObject.transform, false);
            RectTransform fillAreaRect = sliderFillArea.GetComponent<RectTransform>();
            fillAreaRect.anchorMin = new Vector2(0.02f, 0.12f);
            fillAreaRect.anchorMax = new Vector2(0.98f, 0.88f);
            fillAreaRect.offsetMin = Vector2.zero;
            fillAreaRect.offsetMax = Vector2.zero;
            GameObject sliderFill = MakeImage(sliderFillArea.transform, "Fill", Vector2.zero, Vector2.one,
                Vector2.zero, Vector2.zero, new Color(0.05f, 0.75f, 1f, 1f));
            chargeSlider.fillRect = sliderFill.GetComponent<RectTransform>();
            chargeSlider.targetGraphic = sliderFill.GetComponent<Image>();
            Text chargeText = MakeText(abilityPanel.transform, "Charge Percentage", "100%", 15, TextAnchor.LowerLeft,
                new Vector2(0f, 0f), new Vector2(0.45f, 0.2f), Vector2.zero, Vector2.zero);
            Text chargeState = MakeText(abilityPanel.transform, "Charge State", "READY", 15, TextAnchor.LowerRight,
                new Vector2(0.55f, 0f), new Vector2(1f, 0.2f), Vector2.zero, Vector2.zero);
            AbilityChargeHUD abilityHud = abilityPanel.AddComponent<AbilityChargeHUD>();
            GameObject playerForPulse = GameObject.Find("Emerson_PlayerRoot");
            if (playerForPulse != null) SetObject(abilityHud, "pulse", playerForPulse.GetComponent<SupercellPulse>());
            SetObject(abilityHud, "chargeSlider", chargeSlider);
            SetObject(abilityHud, "chargeText", chargeText);
            SetObject(abilityHud, "stateText", chargeState);

            GameObject promptPanel = new GameObject("Interaction Prompt", typeof(RectTransform), typeof(CanvasGroup));
            promptPanel.transform.SetParent(canvasObject.transform, false);
            RectTransform promptRect = promptPanel.GetComponent<RectTransform>();
            promptRect.anchorMin = new Vector2(0.28f, 0.34f);
            promptRect.anchorMax = new Vector2(0.72f, 0.42f);
            promptRect.offsetMin = Vector2.zero;
            promptRect.offsetMax = Vector2.zero;
            Text promptText = MakeText(promptPanel.transform, "Prompt Text", "INTERACT", 22, TextAnchor.MiddleCenter,
                Vector2.zero, Vector2.one, Vector2.zero, Vector2.zero);
            InteractionPromptUI promptUI = promptPanel.AddComponent<InteractionPromptUI>();
            GameObject playerObject = GameObject.Find("Emerson_PlayerRoot");
            if (playerObject != null) SetObject(promptUI, "interaction", playerObject.GetComponent<PlayerInteraction>());
            SetObject(promptUI, "promptText", promptText);
            SetObject(promptUI, "group", promptPanel.GetComponent<CanvasGroup>());

            CreateTouchControls(canvasObject.transform);

            GameObject dialogueManagerObject = new GameObject("Dialogue Manager");
            DialogueManager dialogueManager = dialogueManagerObject.AddComponent<DialogueManager>();
            GameObject panel = new GameObject("Dialogue Panel", typeof(RectTransform), typeof(Image), typeof(CanvasGroup));
            panel.transform.SetParent(canvasObject.transform, false);
            RectTransform panelRect = panel.GetComponent<RectTransform>();
            panelRect.anchorMin = new Vector2(0.12f, 0.05f);
            panelRect.anchorMax = new Vector2(0.88f, 0.32f);
            panelRect.offsetMin = Vector2.zero;
            panelRect.offsetMax = Vector2.zero;
            Image panelImage = panel.GetComponent<Image>();
            panelImage.color = new Color(0.025f, 0.04f, 0.07f, 0.9f);
            CanvasGroup group = panel.GetComponent<CanvasGroup>();

            Text speaker = MakeText(panel.transform, "Speaker", "DIAMOND", 24, TextAnchor.UpperLeft,
                new Vector2(0.04f, 0.72f), new Vector2(0.96f, 0.98f), Vector2.zero, Vector2.zero);
            Text line = MakeText(panel.transform, "Dialogue Text", "Dialogue appears here.", 26, TextAnchor.MiddleLeft,
                new Vector2(0.04f, 0.2f), new Vector2(0.96f, 0.72f), Vector2.zero, Vector2.zero);
            Text counter = MakeText(panel.transform, "Dialogue Counter", "01 / 05", 16, TextAnchor.LowerRight,
                new Vector2(0.7f, 0.02f), new Vector2(0.96f, 0.2f), Vector2.zero, Vector2.zero);
            Button continueButton = MakeButton(panel.transform, "Continue Button", "CONTINUE",
                new Vector2(0.72f, 0.02f), new Vector2(0.96f, 0.2f));
            DialogueContinueButton dialogueContinue = continueButton.gameObject.AddComponent<DialogueContinueButton>();
            SetObject(dialogueContinue, "dialogue", dialogueManager);
            DialogueUI dialogueUI = panel.AddComponent<DialogueUI>();
            SetObject(dialogueUI, "dialogue", dialogueManager);
            SetObject(dialogueUI, "panel", group);
            SetObject(dialogueUI, "speakerText", speaker);
            SetObject(dialogueUI, "dialogueText", line);
            SetObject(dialogueUI, "counterText", counter);
            SetObject(dialogueUI, "subtitleBackground", panelImage);

            GameObject completionPanel = new GameObject("Mission Completion Panel", typeof(RectTransform), typeof(Image));
            completionPanel.transform.SetParent(canvasObject.transform, false);
            RectTransform completionRect = completionPanel.GetComponent<RectTransform>();
            completionRect.anchorMin = new Vector2(0.25f, 0.3f);
            completionRect.anchorMax = new Vector2(0.75f, 0.7f);
            completionRect.offsetMin = Vector2.zero;
            completionRect.offsetMax = Vector2.zero;
            completionPanel.GetComponent<Image>().color = new Color(0.02f, 0.04f, 0.07f, 0.96f);
            Text completeTitle = MakeText(completionPanel.transform, "Completion Title", "MISSION COMPLETE", 32, TextAnchor.MiddleCenter,
                new Vector2(0.05f, 0.55f), new Vector2(0.95f, 0.9f), Vector2.zero, Vector2.zero);
            Text completeDetail = MakeText(completionPanel.transform, "Completion Detail", "You uncovered another piece of the signal.", 20, TextAnchor.MiddleCenter,
                new Vector2(0.08f, 0.28f), new Vector2(0.92f, 0.58f), Vector2.zero, Vector2.zero);
            Button completeContinue = MakeButton(completionPanel.transform, "Completion Continue", "CONTINUE",
                new Vector2(0.32f, 0.06f), new Vector2(0.68f, 0.24f));
            MissionCompletionPanel completion = canvasObject.AddComponent<MissionCompletionPanel>();
            SetObject(completion, "mission", mission);
            SetObject(completion, "panel", completionPanel);
            SetObject(completion, "titleText", completeTitle);
            SetObject(completion, "detailText", completeDetail);
            MissionCompletionContinueButton completionContinue = completeContinue.gameObject.AddComponent<MissionCompletionContinueButton>();
            SetObject(completionContinue, "completionPanel", completion);
            completionPanel.SetActive(false);

            GameMenuController menu = canvasObject.AddComponent<GameMenuController>();
            SetString(menu, "gameplaySceneName", "Calder_Vertical_Slice");
            SetString(menu, "mainMenuSceneName", "");
            GameObject pausePanel = new GameObject("Pause Panel", typeof(RectTransform), typeof(Image));
            pausePanel.transform.SetParent(canvasObject.transform, false);
            RectTransform pauseRect = pausePanel.GetComponent<RectTransform>();
            pauseRect.anchorMin = Vector2.zero;
            pauseRect.anchorMax = Vector2.one;
            pauseRect.offsetMin = Vector2.zero;
            pauseRect.offsetMax = Vector2.zero;
            pausePanel.GetComponent<Image>().color = new Color(0.015f, 0.025f, 0.045f, 0.94f);
            Text pauseTitle = MakeText(pausePanel.transform, "Pause Title", "PAUSED", 38, TextAnchor.MiddleCenter,
                new Vector2(0.25f, 0.68f), new Vector2(0.75f, 0.84f), Vector2.zero, Vector2.zero);
            Button resumeButton = MakeButton(pausePanel.transform, "Resume Button", "RESUME",
                new Vector2(0.36f, 0.52f), new Vector2(0.64f, 0.63f));
            Button restartButton = MakeButton(pausePanel.transform, "Restart Button", "RESTART MISSION",
                new Vector2(0.36f, 0.36f), new Vector2(0.64f, 0.47f));
            GameMenuActionButton resumeAction = resumeButton.gameObject.AddComponent<GameMenuActionButton>();
            SetObject(resumeAction, "menu", menu);
            SetEnum(resumeAction, "actionType", (int)GameMenuActionButton.ActionType.Resume);
            GameMenuActionButton restartAction = restartButton.gameObject.AddComponent<GameMenuActionButton>();
            SetObject(restartAction, "menu", menu);
            SetEnum(restartAction, "actionType", (int)GameMenuActionButton.ActionType.RestartCurrentScene);
            SetObject(menu, "pausePanel", pausePanel);

            Button pauseButton = MakeButton(canvasObject.transform, "Pause Button", "PAUSE",
                new Vector2(1f, 1f), new Vector2(1f, 1f));
            RectTransform pauseButtonRect = pauseButton.GetComponent<RectTransform>();
            pauseButtonRect.pivot = new Vector2(1f, 1f);
            pauseButtonRect.anchoredPosition = new Vector2(-42f, -135f);
            pauseButtonRect.sizeDelta = new Vector2(140f, 48f);
            GameMenuActionButton pauseAction = pauseButton.gameObject.AddComponent<GameMenuActionButton>();
            SetObject(pauseAction, "menu", menu);
            SetEnum(pauseAction, "actionType", (int)GameMenuActionButton.ActionType.TogglePause);
            pausePanel.SetActive(false);
        }

        private static void CreateTouchControls(Transform parent)
        {
            GameObject joystick = MakeImage(parent, "Movement Joystick", new Vector2(0f, 0f), new Vector2(0f, 0f),
                new Vector2(170f, 170f), new Vector2(140f, 140f), new Color(0.1f, 0.2f, 0.3f, 0.45f));
            Image joystickImage = joystick.GetComponent<Image>();
            GameObject handle = MakeImage(joystick.transform, "Joystick Handle", new Vector2(0.5f, 0.5f), new Vector2(0.5f, 0.5f),
                Vector2.zero, new Vector2(58f, 58f), new Color(0.2f, 0.75f, 1f, 0.75f));
            VirtualJoystick virtualJoystick = joystick.AddComponent<VirtualJoystick>();
            SetObject(virtualJoystick, "background", joystick.GetComponent<RectTransform>());
            SetObject(virtualJoystick, "handle", handle.GetComponent<RectTransform>());

            GameObject look = MakeImage(parent, "Camera Look Surface", new Vector2(0.5f, 0f), new Vector2(1f, 1f),
                Vector2.zero, Vector2.zero, new Color(1f, 1f, 1f, 0.01f));
            MobileLookPad lookPad = look.AddComponent<MobileLookPad>();

            MakeAction(parent, "JUMP", MobileActionButton.ActionType.Jump, new Vector2(1f, 0f), new Vector2(-150f, 170f));
            MakeAction(parent, "PULSE", MobileActionButton.ActionType.Ability, new Vector2(1f, 0f), new Vector2(-280f, 115f));
            MakeAction(parent, "SPRINT", MobileActionButton.ActionType.Sprint, new Vector2(0f, 0f), new Vector2(350f, 120f));
            MakeAction(parent, "INTERACT", MobileActionButton.ActionType.Interact, new Vector2(1f, 0f), new Vector2(-150f, 320f));
            MakeAction(parent, "SHIELD", MobileActionButton.ActionType.Shield, new Vector2(1f, 0f), new Vector2(-285f, 245f));
            MakeAction(parent, "DASH", MobileActionButton.ActionType.Dash, new Vector2(1f, 0f), new Vector2(-285f, 375f));
        }

        private static void MakeAction(Transform parent, string label, MobileActionButton.ActionType action,
            Vector2 anchor, Vector2 position)
        {
            GameObject buttonObject = MakeImage(parent, label + " Button", anchor, anchor, position, new Vector2(112f, 112f),
                new Color(0.08f, 0.18f, 0.28f, 0.75f));
            Text text = MakeText(buttonObject.transform, "Label", label, 16, TextAnchor.MiddleCenter,
                Vector2.zero, Vector2.one, Vector2.zero, Vector2.zero);
            MobileActionButton actionButton = buttonObject.AddComponent<MobileActionButton>();
            SerializedObject so = new SerializedObject(actionButton);
            so.FindProperty("actionType").enumValueIndex = (int)action;
            so.ApplyModifiedPropertiesWithoutUndo();
        }

        private static GameObject MakeImage(Transform parent, string name, Vector2 anchorMin, Vector2 anchorMax,
            Vector2 position, Vector2 size, Color color)
        {
            GameObject go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent, false);
            RectTransform rect = go.GetComponent<RectTransform>();
            rect.anchorMin = anchorMin;
            rect.anchorMax = anchorMax;
            rect.anchoredPosition = position;
            if (size != Vector2.zero) rect.sizeDelta = size;
            go.GetComponent<Image>().color = color;
            return go;
        }

        private static Text MakeText(Transform parent, string name, string value, int fontSize, TextAnchor alignment,
            Vector2 anchorMin, Vector2 anchorMax, Vector2 position, Vector2 size)
        {
            GameObject go = new GameObject(name, typeof(RectTransform), typeof(Text));
            go.transform.SetParent(parent, false);
            RectTransform rect = go.GetComponent<RectTransform>();
            rect.anchorMin = anchorMin;
            rect.anchorMax = anchorMax;
            rect.anchoredPosition = position;
            rect.sizeDelta = size;
            Text text = go.GetComponent<Text>();
            text.text = value;
            text.font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            text.fontSize = fontSize;
            text.color = Color.white;
            text.alignment = alignment;
            text.raycastTarget = false;
            return text;
        }

        private static Button MakeButton(Transform parent, string name, string label, Vector2 anchorMin, Vector2 anchorMax)
        {
            GameObject go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(Button));
            go.transform.SetParent(parent, false);
            RectTransform rect = go.GetComponent<RectTransform>();
            rect.anchorMin = anchorMin;
            rect.anchorMax = anchorMax;
            rect.offsetMin = new Vector2(-12f, 4f);
            rect.offsetMax = new Vector2(12f, -4f);
            go.GetComponent<Image>().color = new Color(0.05f, 0.45f, 0.68f, 0.95f);
            Button button = go.GetComponent<Button>();
            MakeText(go.transform, "Button Label", label, 17, TextAnchor.MiddleCenter, Vector2.zero, Vector2.one, Vector2.zero, Vector2.zero);
            return button;
        }

        private static GameObject Cube(string name, Vector3 position, Vector3 scale, Material material)
        {
            GameObject go = GameObject.CreatePrimitive(PrimitiveType.Cube);
            go.name = name;
            go.transform.position = position;
            go.transform.localScale = scale;
            go.GetComponent<Renderer>().sharedMaterial = material;
            return go;
        }

        private static GameObject Sphere(string name, Vector3 position, float scale, Material material, bool collider)
        {
            GameObject go = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            go.name = name;
            go.transform.position = position;
            go.transform.localScale = Vector3.one * scale;
            go.GetComponent<Renderer>().sharedMaterial = material;
            if (!collider) Object.DestroyImmediate(go.GetComponent<Collider>());
            return go;
        }

        private static GameObject Capsule(string name, Transform parent, Vector3 position, Vector3 scale, Material material)
        {
            GameObject go = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            go.name = name;
            if (parent != null) go.transform.SetParent(parent, false);
            go.transform.localPosition = position;
            go.transform.localScale = scale;
            go.GetComponent<Renderer>().sharedMaterial = material;
            return go;
        }

        private static Material MakeMaterial(string name, Color color, bool emission = false)
        {
            Shader shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) shader = Shader.Find("Standard");
            Material material = new Material(shader) { name = name, color = color };
            if (emission && material.HasProperty("_EmissionColor"))
            {
                material.EnableKeyword("_EMISSION");
                material.SetColor("_EmissionColor", color * 1.8f);
            }
            string folder = "Assets/GameData/Materials";
            EnsureFolder("Assets/GameData", "Materials");
            string assetPath = folder + "/" + name + ".mat";
            Material existing = AssetDatabase.LoadAssetAtPath<Material>(assetPath);
            if (existing != null)
            {
                EditorUtility.CopySerialized(material, existing);
                Object.DestroyImmediate(material);
                return existing;
            }
            AssetDatabase.CreateAsset(material, assetPath);
            return material;
        }

        private static void SetObject(Object target, string property, Object value)
        {
            SerializedObject so = new SerializedObject(target);
            SerializedProperty p = so.FindProperty(property);
            if (p != null) { p.objectReferenceValue = value; so.ApplyModifiedPropertiesWithoutUndo(); }
        }

        private static void SetString(Object target, string property, string value)
        {
            SerializedObject so = new SerializedObject(target);
            SerializedProperty p = so.FindProperty(property);
            if (p != null) { p.stringValue = value; so.ApplyModifiedPropertiesWithoutUndo(); }
        }

        private static void SetBool(Object target, string property, bool value)
        {
            SerializedObject so = new SerializedObject(target);
            SerializedProperty p = so.FindProperty(property);
            if (p != null) { p.boolValue = value; so.ApplyModifiedPropertiesWithoutUndo(); }
        }


        private static void SetLayerMask(Object target, string property, int value)
        {
            SerializedObject so = new SerializedObject(target);
            SerializedProperty p = so.FindProperty(property);
            if (p != null) { p.intValue = value; so.ApplyModifiedPropertiesWithoutUndo(); }
        }

        private static void SetEnum(Object target, string property, int value)
        {
            SerializedObject so = new SerializedObject(target);
            SerializedProperty p = so.FindProperty(property);
            if (p != null) { p.enumValueIndex = value; so.ApplyModifiedPropertiesWithoutUndo(); }
        }

        private static void SetInt(Object target, string property, int value)
        {
            SerializedObject so = new SerializedObject(target);
            SerializedProperty p = so.FindProperty(property);
            if (p != null) { p.intValue = value; so.ApplyModifiedPropertiesWithoutUndo(); }
        }

        private static void SetFloat(Object target, string property, float value)
        {
            SerializedObject so = new SerializedObject(target);
            SerializedProperty p = so.FindProperty(property);
            if (p != null) { p.floatValue = value; so.ApplyModifiedPropertiesWithoutUndo(); }
        }
    }
}
#endif
