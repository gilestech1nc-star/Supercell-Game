using UnityEngine;

namespace GilesTech.Supercell.Input
{
    /// <summary>Frame-based input bridge shared by on-screen controls and gameplay systems.</summary>
    public static class MobileInputState
    {
        public static Vector2 Move { get; set; }
        public static Vector2 Look { get; set; }
        public static bool SprintHeld { get; set; }

        private static bool jumpPressed;
        private static bool interactPressed;
        private static bool abilityPressed;

        public static void PressJump() => jumpPressed = true;
        public static void PressInteract() => interactPressed = true;
        public static void PressAbility() => abilityPressed = true;

        public static bool ConsumeJump()
        {
            bool value = jumpPressed;
            jumpPressed = false;
            return value;
        }

        public static bool ConsumeInteract()
        {
            bool value = interactPressed;
            interactPressed = false;
            return value;
        }

        public static bool ConsumeAbility()
        {
            bool value = abilityPressed;
            abilityPressed = false;
            return value;
        }

        public static void ResetAll()
        {
            Move = Vector2.zero;
            Look = Vector2.zero;
            SprintHeld = false;
            jumpPressed = false;
            interactPressed = false;
            abilityPressed = false;
        }
    }
}