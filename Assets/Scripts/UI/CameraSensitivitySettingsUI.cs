using UnityEngine;
using UnityEngine.UI;
using GilesTech.Supercell.Player;

namespace Supercell.UI
{
    /// <summary>Loads and persists the player's third-person camera sensitivity.</summary>
    [DisallowMultipleComponent]
    public sealed class CameraSensitivitySettingsUI : MonoBehaviour
    {
        private const string SensitivityKey = "supercell_camera_sensitivity";
        private const float DefaultSensitivity = 0.12f;

        [SerializeField] private Slider sensitivitySlider;
        [SerializeField] private ThirdPersonCameraRig cameraRig;

        private void OnEnable()
        {
            if (sensitivitySlider == null) return;

            sensitivitySlider.minValue = 0.02f;
            sensitivitySlider.maxValue = 0.5f;

            float saved = PlayerPrefs.GetFloat(
                SensitivityKey,
                cameraRig != null ? cameraRig.LookSensitivity : DefaultSensitivity);

            sensitivitySlider.SetValueWithoutNotify(Mathf.Clamp(saved, 0.02f, 0.5f));
            sensitivitySlider.onValueChanged.RemoveListener(ApplySensitivity);
            sensitivitySlider.onValueChanged.AddListener(ApplySensitivity);
            ApplySensitivity(sensitivitySlider.value);
        }

        private void OnDisable()
        {
            if (sensitivitySlider != null)
                sensitivitySlider.onValueChanged.RemoveListener(ApplySensitivity);
        }

        public void ApplySensitivity(float value)
        {
            float safeValue = Mathf.Clamp(value, 0.02f, 0.5f);
            if (cameraRig != null)
                cameraRig.SetLookSensitivity(safeValue);
            else
            {
                PlayerPrefs.SetFloat(SensitivityKey, safeValue);
                PlayerPrefs.Save();
            }
        }
    }
}