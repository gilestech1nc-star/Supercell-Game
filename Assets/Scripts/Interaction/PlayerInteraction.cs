using System;
using UnityEngine;
using GilesTech.Supercell.Input;
using Supercell.Dialogue;

namespace Supercell.Interaction
{
    /// <summary>Camera-centred interaction scan driven by the existing mobile interact button.</summary>
    public sealed class PlayerInteraction : MonoBehaviour
    {
        [SerializeField] private Camera viewCamera;
        [SerializeField, Min(0.5f)] private float interactionRange = 3f;
        [SerializeField] private LayerMask interactionLayers = ~0;

        public event Action<string, bool> PromptChanged;

        private InteractableTarget currentTarget;
        private InteractableTarget lastPromptTarget;

        private void Awake()
        {
            if (viewCamera == null) viewCamera = Camera.main;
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
            if (viewCamera != null &&
                Physics.Raycast(viewCamera.transform.position, viewCamera.transform.forward,
                    out RaycastHit hit, interactionRange, interactionLayers, QueryTriggerInteraction.Ignore))
            {
                currentTarget = hit.collider.GetComponentInParent<InteractableTarget>();
                if (currentTarget != null && !currentTarget.CanInteract)
                    currentTarget = null;
            }

            if (currentTarget != lastPromptTarget)
            {
                lastPromptTarget = currentTarget;
                PromptChanged?.Invoke(currentTarget != null ? currentTarget.Prompt : string.Empty,
                    currentTarget != null);
            }
        }

        public bool TryInteract()
        {
            if (currentTarget == null) return false;
            if (DialogueManager.Instance != null && DialogueManager.Instance.IsPlaying) return false;
            return currentTarget.Interact();
        }
    }
}