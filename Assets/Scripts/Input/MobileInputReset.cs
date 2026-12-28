using UnityEngine;

namespace GilesTech.Supercell.Input
{
    /// <summary>Clears held mobile input when the app is paused, loses focus or is disabled.</summary>
    public sealed class MobileInputReset : MonoBehaviour
    {
        private void OnApplicationPause(bool paused)
        {
            if (paused) MobileInputState.ResetAll();
        }

        private void OnApplicationFocus(bool hasFocus)
        {
            if (!hasFocus) MobileInputState.ResetAll();
        }

        private void OnDisable() => MobileInputState.ResetAll();
    }
}