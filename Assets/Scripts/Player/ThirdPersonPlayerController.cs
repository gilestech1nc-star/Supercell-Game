using UnityEngine;
using GilesTech.Supercell.Input;
using Supercell.Abilities;
using Supercell.Dialogue;

namespace GilesTech.Supercell.Player
{
    [RequireComponent(typeof(CharacterController))]
    public sealed class ThirdPersonPlayerController : MonoBehaviour
    {
        [Header("References")]
        [SerializeField] private Transform cameraTransform;
        [SerializeField] private Animator animator;
        [SerializeField] private string jumpTrigger = "Jump";

        [Header("Movement")]
        [SerializeField, Min(0.1f)] private float walkSpeed = 3.8f;
        [SerializeField, Min(0.1f)] private float sprintSpeed = 5.8f;
        [SerializeField, Min(0f)] private float rotationSharpness = 14f;
        [SerializeField, Min(0f)] private float gravity = 22f;
        [SerializeField, Min(0f)] private float jumpHeight = 1.1f;

        private CharacterController characterController;
        private ResonanceCombatController resonanceCombat;
        private int jumpHash;
        private float verticalVelocity;

        private void Awake()
        {
            characterController = GetComponent<CharacterController>();
            resonanceCombat = GetComponent<ResonanceCombatController>();
            if (cameraTransform == null && Camera.main != null)
                cameraTransform = Camera.main.transform;
            if (animator == null) animator = GetComponentInChildren<Animator>();
            jumpHash = Animator.StringToHash(jumpTrigger);
        }

        private void Update()
        {
            // Dialogue is a focused story moment: stop gameplay movement and discard
            // touch actions until the player advances or closes the conversation.
            if (DialogueManager.Instance != null && DialogueManager.Instance.IsPlaying)
            {
                MobileInputState.ResetAll();
                characterController.Move(Vector3.zero);
                return;
            }

            Vector2 input = Vector2.ClampMagnitude(MobileInputState.Move, 1f);
            Vector3 forward = cameraTransform != null
                ? Vector3.ProjectOnPlane(cameraTransform.forward, Vector3.up).normalized
                : Vector3.forward;
            Vector3 right = cameraTransform != null
                ? Vector3.ProjectOnPlane(cameraTransform.right, Vector3.up).normalized
                : Vector3.right;

            Vector3 moveDirection = forward * input.y + right * input.x;
            if (moveDirection.sqrMagnitude > 1f) moveDirection.Normalize();

            float speed = MobileInputState.SprintHeld ? sprintSpeed : walkSpeed;
            if (characterController.isGrounded)
            {
                if (verticalVelocity < 0f) verticalVelocity = -2f;
                if (MobileInputState.ConsumeJump())
                {
                    verticalVelocity = Mathf.Sqrt(jumpHeight * 2f * gravity);
                    if (animator != null) animator.SetTrigger(jumpHash);
                }
            }
            else
            {
                verticalVelocity -= gravity * Time.deltaTime;
                MobileInputState.ConsumeJump();
            }

            // Keep all CharacterController movement in one place. Applying dash
            // movement here avoids two Move() calls competing in the same frame.
            Vector3 velocity = resonanceCombat != null && resonanceCombat.IsDashing
                ? resonanceCombat.DashVelocity
                : moveDirection * speed;
            velocity.y = verticalVelocity;
            characterController.Move(velocity * Time.deltaTime);

            if (moveDirection.sqrMagnitude > 0.001f)
            {
                Quaternion targetRotation = Quaternion.LookRotation(moveDirection, Vector3.up);
                transform.rotation = Quaternion.Slerp(
                    transform.rotation, targetRotation,
                    rotationSharpness * Time.deltaTime);
            }
        }
    }
}