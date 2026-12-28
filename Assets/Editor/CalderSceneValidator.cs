#if UNITY_EDITOR
using System.Collections.Generic;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using Supercell.Gameplay;
using Supercell.Dialogue;
using Supercell.Interaction;
using Supercell.Save;
using Supercell.UI;
using GilesTech.Supercell.Player;
using GilesTech.Supercell.Input;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>Checks the generated Calder scene wiring and reports actionable issues.</summary>
    public static class CalderSceneValidator
    {
        private static GameObject FindSceneObject(string objectName)
        {
            var activeScene = EditorSceneManager.GetActiveScene();
            GameObject[] allObjects = Resources.FindObjectsOfTypeAll<GameObject>();
            for (int i = 0; i < allObjects.Length; i++)
            {
                GameObject candidate = allObjects[i];
                if (candidate != null && candidate.scene == activeScene &&
                    string.Equals(candidate.name, objectName, System.StringComparison.Ordinal))
                    return candidate;
            }
            return null;
        }

        [MenuItem("Tools/SUPERCELL/Validate Calder Vertical Slice")]
        public static void Validate()
        {
            List<string> errors = new List<string>();
            List<string> warnings = new List<string>();

            if (EditorSceneManager.GetActiveScene().path != "Assets/Scenes/Calder_Vertical_Slice.unity")
                errors.Add("Open Assets/Scenes/Calder_Vertical_Slice.unity before running validation.");

            MissionManager mission = Object.FindObjectOfType<MissionManager>(true);
            if (mission == null) errors.Add("MissionManager is missing.");
            else
            {
                string[] expected = { "leave_home", "reach_signal", "find_diamond", "investigate_signal" };
                if (mission.Objectives.Count != expected.Length)
                    errors.Add("Mission must contain exactly four opening objectives.");
                else
                {
                    for (int i = 0; i < expected.Length; i++)
                        if (mission.Objectives[i].Id != expected[i])
                            errors.Add("Mission objective " + i + " should be '" + expected[i] + "'.");
                }
            }

            GameObject player = GameObject.Find("Emerson_PlayerRoot");
            if (player == null) errors.Add("Emerson_PlayerRoot is missing.");
            else
            {
                if (player.GetComponent<CharacterController>() == null) errors.Add("Player CharacterController is missing.");
                if (player.GetComponent<ThirdPersonPlayerController>() == null) errors.Add("ThirdPersonPlayerController is missing.");
                PlayerAnimatorDriver animationDriver = player.GetComponent<PlayerAnimatorDriver>();
                if (animationDriver == null)
                    warnings.Add("PlayerAnimatorDriver is missing.");
                else
                {
                    Animator sceneAnimator = player.GetComponentInChildren<Animator>(true);
                    if (sceneAnimator == null)
                        warnings.Add("No character Animator is present. The capsule fallback will not animate until an imported character prefab is added.");
                    else
                    {
                        if (sceneAnimator.avatar == null || !sceneAnimator.avatar.isHuman)
                            warnings.Add("Emerson Animator does not have a valid Humanoid Avatar.");
                        if (sceneAnimator.runtimeAnimatorController == null)
                            warnings.Add("Emerson Animator has no controller. Import the starter clips and build the character prefab again.");
                    }
                }
                if (player.GetComponent<MobileInputReset>() == null) errors.Add("MobileInputReset is missing from the player.");
                PlayerInteraction interaction = player.GetComponent<PlayerInteraction>();
                if (interaction == null) errors.Add("PlayerInteraction is missing.");
                else
                {
                    SerializedObject so = new SerializedObject(interaction);
                    if (so.FindProperty("playerRoot").objectReferenceValue != player.transform)
                        errors.Add("PlayerInteraction.playerRoot must reference Emerson_PlayerRoot.");
                }
                if (player.GetComponent<global::Supercell.Abilities.SupercellPulse>() == null)
                    errors.Add("SupercellPulse is missing from the player.");
                if (player.GetComponent<global::Supercell.Abilities.ResonanceCombatController>() == null)
                    errors.Add("ResonanceCombatController is missing; primary mobile pulse input must have one owner.");
            }

            Camera camera = Camera.main;
            if (camera == null) errors.Add("A camera tagged MainCamera is missing.");
            else
            {
                ThirdPersonCameraRig rig = camera.GetComponent<ThirdPersonCameraRig>();
                if (rig == null) errors.Add("ThirdPersonCameraRig is missing from Main Camera.");
                else if (player != null)
                {
                    SerializedObject so = new SerializedObject(rig);
                    if (so.FindProperty("target").objectReferenceValue != player.transform)
                        errors.Add("ThirdPersonCameraRig target is not assigned to the player.");
                }
            }

            if (Object.FindObjectOfType<DialogueManager>(true) == null)
                errors.Add("DialogueManager is missing.");
            if (Object.FindObjectOfType<DialogueUI>(true) == null)
                errors.Add("DialogueUI is missing.");
            if (Object.FindObjectOfType<DialogueContinueButton>(true) == null)
                errors.Add("DialogueContinueButton is missing.");
            if (Object.FindObjectOfType<MissionCompletionContinueButton>(true) == null)
                errors.Add("MissionCompletionContinueButton is missing.");
            if (Object.FindObjectOfType<GameMenuController>(true) == null)
                errors.Add("GameMenuController is missing.");
            GameMenuActionButton[] menuButtons = Object.FindObjectsOfType<GameMenuActionButton>(true);
            if (menuButtons.Length < 3)
                errors.Add("Pause, resume and restart menu action buttons are not all present.");
            if (Object.FindObjectOfType<MissionHUD>(true) == null)
                errors.Add("MissionHUD is missing.");
            if (Object.FindObjectOfType<InteractionPromptUI>(true) == null)
                errors.Add("InteractionPromptUI is missing.");
            if (Object.FindObjectOfType<AbilityChargeHUD>(true) == null)
                errors.Add("AbilityChargeHUD is missing.");
            if (Object.FindObjectOfType<MissionCompletionPanel>(true) == null)
                errors.Add("MissionCompletionPanel is missing.");
            CheckpointSystem checkpointSystem = Object.FindObjectOfType<CheckpointSystem>(true);
            if (checkpointSystem == null)
                errors.Add("CheckpointSystem is missing.");
            else
            {
                SerializedObject checkpointSo = new SerializedObject(checkpointSystem);
                if (player != null && checkpointSo.FindProperty("player").objectReferenceValue != player.transform)
                    errors.Add("CheckpointSystem.player must reference Emerson_PlayerRoot.");
                if (mission != null && checkpointSo.FindProperty("mission").objectReferenceValue != mission)
                    errors.Add("CheckpointSystem.mission must reference the opening MissionManager.");
                if (!checkpointSo.FindProperty("loadCheckpointOnStart").boolValue)
                    errors.Add("CheckpointSystem must load an existing save when the Calder scene starts, so Continue can restore progress.");
            }

            if (Object.FindObjectOfType<EventSystem>(true) == null)
                errors.Add("EventSystem is missing.");
            if (Object.FindObjectOfType<StandaloneInputModule>(true) == null)
                errors.Add("StandaloneInputModule is missing; generated legacy UI touch controls need an active input module.");

            GameObject diamondObject = GameObject.Find("Diamond_NPC");
            if (diamondObject == null)
                errors.Add("Diamond NPC root is missing.");
            else
            {
                if (diamondObject.GetComponent<CapsuleCollider>() == null)
                    errors.Add("Diamond NPC root needs a capsule interaction collider.");
                InteractableTarget diamondTarget = diamondObject.GetComponent<InteractableTarget>();
                if (diamondTarget == null)
                    errors.Add("Diamond NPC root is missing its InteractableTarget component.");
                else
                {
                    SerializedObject diamondSo = new SerializedObject(diamondTarget);
                    if (diamondSo.FindProperty("dialogue").objectReferenceValue == null)
                        errors.Add("Diamond's first-meeting dialogue sequence is not assigned.");
                }

                GameObject diamondPrefab = AssetDatabase.LoadAssetAtPath<GameObject>("Assets/Prefabs/Characters/Diamond.prefab");
                Transform diamondVisual = diamondObject.transform.Find("Diamond_Visual");
                if (diamondPrefab != null && diamondVisual == null)
                    errors.Add("Diamond prefab exists but was not instantiated under Diamond_NPC. Rebuild the Calder scene.");
                else if (diamondVisual != null && diamondVisual.GetComponent<DialogueAnimationCue>() == null)
                    warnings.Add("Diamond visual has no DialogueAnimationCue; speaker lines will not trigger its talk gesture.");
            }
            if (player != null)
            {
                GameObject emersonPrefab = AssetDatabase.LoadAssetAtPath<GameObject>("Assets/Prefabs/Characters/Emerson.prefab");
                Transform emersonVisual = player.transform.Find("Emerson_Visual");
                if (emersonPrefab != null && emersonVisual == null)
                    errors.Add("Emerson prefab exists but was not instantiated under Emerson_PlayerRoot. Rebuild the Calder scene.");
                else if (emersonVisual != null && emersonVisual.GetComponent<DialogueAnimationCue>() == null)
                    warnings.Add("Emerson visual has no DialogueAnimationCue; his dialogue lines will not trigger a talk gesture.");
            }
            if (GameObject.Find("Reactive Signal Clue") == null)
                errors.Add("Reactive signal receiver is missing.");
            GameObject memoryEcho = FindSceneObject("Resonance Memory Echo — First Fragment");
            if (memoryEcho == null)
                errors.Add("The signature resonance memory echo is missing.");
            else
            {
                global::Supercell.Abilities.ResonanceMemoryEcho echo =
                    memoryEcho.GetComponent<global::Supercell.Abilities.ResonanceMemoryEcho>();
                if (echo == null)
                    errors.Add("The resonance memory echo is missing its reactive component.");
                else
                {
                    SerializedObject echoSo = new SerializedObject(echo);
                    if (echoSo.FindProperty("visualRoot").objectReferenceValue == null)
                        errors.Add("The resonance memory echo has no reveal visual assigned.");
                    SphereCollider detection = memoryEcho.GetComponent<SphereCollider>();
                    if (detection == null || !detection.isTrigger || detection.radius <= 0f)
                        errors.Add("The resonance memory echo needs an active trigger collider so pulse overlap can discover it.");
                }
            }
            if (FindSceneObject("Signal Clue Revealed Marker") == null)
                errors.Add("Signal clue reveal marker is missing.");
            if (GameObject.Find("Supercell Charge Cache") == null)
                errors.Add("Supercell charge cache is missing.");
            GameObject barrier = GameObject.Find("Pulse-Responsive Barrier");
            if (barrier == null)
                errors.Add("Pulse-responsive barrier is missing.");
            else if (barrier.GetComponent<global::Supercell.Abilities.DestructibleEnvironmentProp>() == null)
                errors.Add("Pulse-responsive barrier is missing its DestructibleEnvironmentProp component.");
            if (FindSceneObject("Calder Gateway Header") == null)
                errors.Add("Calder District 07 gateway is missing.");
            string[] pylonNames = { "Signal Pylon A", "Signal Pylon B", "Signal Pylon C" };
            for (int i = 0; i < pylonNames.Length; i++)
            {
                GameObject pylon = FindSceneObject(pylonNames[i]);
                if (pylon == null)
                    errors.Add(pylonNames[i] + " is missing.");
                else
                {
                    if (pylon.GetComponent<global::Supercell.Abilities.SupercellPulseReactiveProp>() == null)
                        errors.Add(pylonNames[i] + " is missing its pulse-reactive visual component.");
                    if (pylon.GetComponent<Collider>() == null)
                        errors.Add(pylonNames[i] + " needs a collider so the pulse overlap query can detect it.");
                }
            }

            if (errors.Count == 0)
                Debug.Log("SUPERCELL Calder validation passed with " + warnings.Count + " warning(s).");
            else
                Debug.LogError("SUPERCELL Calder validation found " + errors.Count + " error(s).");

            foreach (string warning in warnings) Debug.LogWarning(warning);
            foreach (string error in errors) Debug.LogError(error);

            string message = errors.Count == 0
                ? "No blocking scene wiring errors found. Warnings: " + warnings.Count +
                  "\n\nThis is an Editor structure check, not a Play Mode or Android device test."
                : "Errors: " + errors.Count + "\n\n" + string.Join("\n", errors) +
                  "\n\nFix these in the scene and run validation again.";

            if (Application.isBatchMode && errors.Count > 0) throw new System.InvalidOperationException(message);
            if (!Application.isBatchMode) EditorUtility.DisplayDialog("SUPERCELL Calder Validation", message, "OK");
        }
    }
}
#endif
