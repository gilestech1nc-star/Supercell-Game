using UnityEngine;

namespace GilesTech.Supercell.Input
{
    /// <summary>Frame-based input bridge shared by on-screen controls and gameplay systems.</summary>
    public static class MobileInputState
    {
        public static Vector2 Move { get; set; }
        public static bool SprintHeld { get; set; }

        private static Vector2 lookDelta;
        private static bool jumpPressed;
        private static bool interactPressed;
        private static bool abilityPressed;
        private static bool shieldPressed;
        private static bool dashPressed;

        /// <summary>Adds a one-frame camera-look delta from the right-side touch pad.</summary>
        public static void AddLookDelta(Vector2 delta) => lookDelta += delta;

        /// <summary>Returns and clears accumulated camera-look input.</summary>
        public static Vector2 ConsumeLookDelta()
        {
            Vector2 value = lookDelta;
            lookDelta = Vector2.zero;
            return value;
        }

        public static void PressJump() => jumpPressed = true;
        public static void PressInteract() => interactPressed = true;
        public static void PressAbility() => abilityPressed = true;
        public static void PressShield() => shieldPressed = true;
        public static void PressDash() => dashPressed = true;

        public static bool ConsumeJump() => Consume(ref jumpPressed);
        public static bool ConsumeInteract() => Consume(ref interactPressed);
        public static bool ConsumeAbility() => Consume(ref abilityPressed);
        public static bool ConsumeShield() => Consume(ref shieldPressed);
        public static bool ConsumeDash() => Consume(ref dashPressed);

        private static bool Consume(ref bool value)
        {
            bool pressed = value;
            value = false;
            return pressed;
        }

        public static void ResetAll()
        {
            Move = Vector2.zero;
            SprintHeld = false;
            lookDelta = Vector2.zero;
            jumpPressed = false;
            interactPressed = false;
            abilityPressed = false;
            shieldPressed = false;
            dashPressed = false;
        }
    }
}