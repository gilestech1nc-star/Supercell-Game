using UnityEngine;
using GilesTech.Supercell.Input;

namespace GilesTech.Supercell.Player
{
    /// <summary>Feeds the character Animator from the existing CharacterController and mobile input.</summary>
    [RequireComponent(typeof(CharacterController))]
    public sealed class PlayerAnimatorDriver : MonoBehaviour
    {
        [SerializeField] private Animator animator;
        [SerializeField] private float speedDampTime = 0.12f;
        [SerializeField, Min(0.1f)] private float maximumMoveSpeed = 5.8f;
        [SerializeField] private string speedParameter = "MoveSpeed";
        [SerializeField] private string groundedParameter = "IsGrounded";
        [SerializeField] private string sprintParameter = "IsSprinting";
        [SerializeField] private string jumpTrigger = "Jump";
        [SerializeField] private string pulseTrigger = "Pulse";

        private CharacterController controller;
        private int speedHash, groundedHash, sprintHash, jumpHash, pulseHash;
        private bool wasGrounded;

        private void Awake()
        {
            controller = GetComponent<CharacterController>();
            if (animator == null) animator = GetComponentInChildren<Animator>();
            speedHash = Animator.StringToHash(speedParameter);
            groundedHash = Animator.StringToHash(groundedParameter);
            sprintHash = Animator.StringToHash(sprintParameter);
            jumpHash = Animator.StringToHash(jumpTrigger);
            pulseHash = Animator.StringToHash(pulseTrigger);
            wasGrounded = controller.isGrounded;
        }

        private void Update()
        {
            if (animator == null) return;

            // Use actual controller motion so blend trees reflect dash, collisions and blocked input.
            Vector3 planarVelocity = controller.velocity;
            planarVelocity.y = 0f;
            float speed = Mathf.Clamp01(planarVelocity.magnitude / maximumMoveSpeed);
            animator.SetFloat(speedHash, speed, speedDampTime, Time.deltaTime);
            animator.SetBool(groundedHash, controller.isGrounded);
            animator.SetBool(sprintHash, MobileInputState.SprintHeld && MobileInputState.Move.sqrMagnitude > 0.01f);

            if (!wasGrounded && controller.isGrounded)
                animator.ResetTrigger(jumpHash);
            wasGrounded = controller.isGrounded;
        }

        public void PlayJump() { if (animator != null) animator.SetTrigger(jumpHash); }
        public void PlayPulse() { if (animator != null) animator.SetTrigger(pulseHash); }
    }
}