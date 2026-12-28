using System;
using UnityEngine;
using GilesTech.Supercell.Input;
using Supercell.Dialogue;

namespace Supercell.Interaction
{
    /// <summary>Camera-centred interaction scan that safely ignores the player's own colliders.</summary>
    public sealed class PlayerInteraction : MonoBehaviour
    {
        [SerializeField] private Camera viewCamera;
        [SerializeField] private Transform playerRoot;
        [SerializeField, Min(0.5f)] private float interactionRange = 3f;
        [SerializeField] private LayerMask interactionLayers = ~0;
        [SerializeField, Min(4)] private int raycastBufferSize = 16;

        public event Action<string, bool> PromptChanged;
        public string CurrentPrompt => currentTarget != null ? currentTarget.Prompt : string.Empty;
        public bool HasCurrentTarget => currentTarget != null;

        private InteractableTarget currentTarget;
        private InteractableTarget lastPromptTarget;
        private RaycastHit[] hitBuffer;

        private void Awake()
        {
            if (viewCamera == null) viewCamera = Camera.main;
            if (playerRoot == null) playerRoot = transform.root;
            hitBuffer = new RaycastHit[Mathf.Max(4, raycastBufferSize)];
        }

        private void Update()
        {
            Scan();
            if (MobileInputState.ConsumeInteract())
                TryInteract();
        }

        private void Scan()
        {
            currentTarget = null;
            if (viewCamera != null)
            {
                int hitCount = Physics.RaycastNonAlloc(
                    viewCamera.transform.position,
                    viewCamera.transform.forward,
                    hitBuffer,
                    interactionRange,
                    interactionLayers,
                    QueryTriggerInteraction.Ignore);

                float nearestDistance = float.PositiveInfinity;
                for (int i = 0; i < hitCount; i++)
                {
                    RaycastHit hit = hitBuffer[i];
                    if (hit.collider == null) continue;

                    Transform hitTransform = hit.collider.transform;
                    if (playerRoot != null && hitTransform.IsChildOf(playerRoot))
                        continue;

                    InteractableTarget candidate =
                        hit.collider.GetComponentInParent<InteractableTarget>();

                    if (candidate == null || !candidate.CanInteract ||
                        hit.distance >= nearestDistance)
                        continue;

                    nearestDistance = hit.distance;
                    currentTarget = candidate;
                }
            }

            if (currentTarget != lastPromptTarget)
            {
                lastPromptTarget = currentTarget;
                PromptChanged?.Invoke(
                    currentTarget != null ? currentTarget.Prompt : string.Empty,
                    currentTarget != null);
            }
        }

        public bool TryInteract()
        {
            if (currentTarget == null) return false;
            if (DialogueManager.Instance != null && DialogueManager.Instance.IsPlaying) return false;
            return currentTarget.Interact();
        }

        private void OnDisable()
        {
            currentTarget = null;
            if (lastPromptTarget == null) return;

            lastPromptTarget = null;
            PromptChanged?.Invoke(string.Empty, false);
        }

        private void OnValidate()
        {
            interactionRange = Mathf.Max(0.5f, interactionRange);
            raycastBufferSize = Mathf.Max(4, raycastBufferSize);
        }
    }
}
