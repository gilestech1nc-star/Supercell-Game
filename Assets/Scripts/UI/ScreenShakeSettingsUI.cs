using UnityEngine;
using UnityEngine.UI;
using GilesTech.Supercell.Player;

namespace GilesTech.Supercell.UI
{
    /// <summary>Connects a Unity UI Toggle to the camera's reduced screen-shake preference.</summary>
    public sealed class ScreenShakeSettingsUI : MonoBehaviour
    {
        [SerializeField] private Toggle reducedShakeToggle;
        [SerializeField] private ThirdPersonCameraRig cameraRig;

        private bool isSynchronising;

        private void OnEnable()
        {
            if (reducedShakeToggle == null) return;

            if (cameraRig == null) cameraRig = FindObjectOfType<ThirdPersonCameraRig>();
            isSynchronising = true;
            reducedShakeToggle.isOn = cameraRig == null || cameraRig.ReducedScreenShake;
            isSynchronising = false;
            reducedShakeToggle.onValueChanged.AddListener(OnToggleChanged);
        }

        private void OnDisable()
        {
            if (reducedShakeToggle != null)
                reducedShakeToggle.onValueChanged.RemoveListener(OnToggleChanged);
        }

        private void OnToggleChanged(bool reduced)
        {
            if (isSynchronising) return;
            if (cameraRig == null) cameraRig = FindObjectOfType<ThirdPersonCameraRig>();
            if (cameraRig != null) cameraRig.SetReducedScreenShake(reduced);
        }
    }
}
