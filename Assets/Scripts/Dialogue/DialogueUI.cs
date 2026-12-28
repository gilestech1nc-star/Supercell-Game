using UnityEngine;
using UnityEngine.UI;

namespace Supercell.Dialogue
{
    /// <summary>Connects the dialogue runtime to legacy Unity UI Text and a CanvasGroup.</summary>
    public sealed class DialogueUI : MonoBehaviour
    {
        [SerializeField] private DialogueManager dialogue;
        [SerializeField] private CanvasGroup panel;
        [SerializeField] private Text speakerText;
        [SerializeField] private Text dialogueText;
        [SerializeField] private Text counterText;
        [SerializeField] private Image subtitleBackground;

        private const string SubtitleScaleKey = "supercell_subtitle_scale";
        private const string SubtitleBackgroundAlphaKey = "supercell_subtitle_background_alpha";
        private int speakerBaseSize;
        private int dialogueBaseSize;
        private int counterBaseSize;

        private void Awake()
        {
            if (dialogue == null) dialogue = DialogueManager.Instance;

            speakerBaseSize = speakerText != null ? speakerText.fontSize : 0;
            dialogueBaseSize = dialogueText != null ? dialogueText.fontSize : 0;
            counterBaseSize = counterText != null ? counterText.fontSize : 0;

            ApplySubtitleScale(PlayerPrefs.GetInt(SubtitleScaleKey, 0), false);
            ApplySubtitleBackgroundAlpha(PlayerPrefs.GetFloat(SubtitleBackgroundAlphaKey, 0.82f), false);
            SetVisible(false);
        }

        /// <summary>0 = Standard, 1 = Large, 2 = Extra Large.</summary>
        public void SetSubtitleScale(int preset)
        {
            ApplySubtitleScale(preset, true);
        }

        public int GetSubtitleScale() => PlayerPrefs.GetInt(SubtitleScaleKey, 0);

        public void SetSubtitleBackgroundAlpha(float alpha)
        {
            ApplySubtitleBackgroundAlpha(alpha, true);
        }

        private void ApplySubtitleScale(int preset, bool save)
        {
            int safePreset = Mathf.Clamp(preset, 0, 2);
            float multiplier = safePreset == 0 ? 1f : safePreset == 1 ? 1.2f : 1.4f;

            if (speakerText != null) speakerText.fontSize = Mathf.Max(1, Mathf.RoundToInt(speakerBaseSize * multiplier));
            if (dialogueText != null) dialogueText.fontSize = Mathf.Max(1, Mathf.RoundToInt(dialogueBaseSize * multiplier));
            if (counterText != null) counterText.fontSize = Mathf.Max(1, Mathf.RoundToInt(counterBaseSize * multiplier));

            if (save)
            {
                PlayerPrefs.SetInt(SubtitleScaleKey, safePreset);
                PlayerPrefs.Save();
            }
        }

        private void ApplySubtitleBackgroundAlpha(float alpha, bool save)
        {
            float safeAlpha = Mathf.Clamp(alpha, 0.55f, 1f);
            if (subtitleBackground != null)
            {
                Color color = subtitleBackground.color;
                color.a = safeAlpha;
                subtitleBackground.color = color;
            }

            if (save)
            {
                PlayerPrefs.SetFloat(SubtitleBackgroundAlphaKey, safeAlpha);
                PlayerPrefs.Save();
            }
        }

        private void OnEnable()
        {
            if (dialogue == null) dialogue = DialogueManager.Instance;
            if (dialogue == null) return;

            dialogue.LineChanged += ShowLine;
            dialogue.DialogueEnded += Hide;
        }

        private void OnDisable()
        {
            if (dialogue == null) return;
            dialogue.LineChanged -= ShowLine;
            dialogue.DialogueEnded -= Hide;
        }

        public void ContinuePressed()
        {
            if (dialogue != null) dialogue.Advance();
        }

        private void ShowLine(DialogueLine line, int current, int total)
        {
            if (line == null) return;
            if (speakerText != null) speakerText.text = line.Speaker;
            if (dialogueText != null) dialogueText.text = line.Text;
            if (counterText != null) counterText.text = current.ToString("00") + " / " + total.ToString("00");
            SetVisible(true);
        }

        private void Hide()
        {
            SetVisible(false);
        }

        private void SetVisible(bool visible)
        {
            if (panel == null) return;
            panel.alpha = visible ? 1f : 0f;
            panel.interactable = visible;
            panel.blocksRaycasts = visible;
        }
    }
}