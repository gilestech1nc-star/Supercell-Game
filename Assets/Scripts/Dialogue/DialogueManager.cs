using System;
using UnityEngine;

namespace Supercell.Dialogue
{
    /// <summary>Owns dialogue playback without depending on a particular UI package.</summary>
    public sealed class DialogueManager : MonoBehaviour
    {
        public static DialogueManager Instance { get; private set; }

        public event Action<DialogueLine, int, int> LineChanged;
        public event Action DialogueEnded;

        private DialogueSequence activeSequence;
        private int lineIndex = -1;

        public bool IsPlaying => activeSequence != null;
        public DialogueLine CurrentLine =>
            IsPlaying && lineIndex >= 0 && lineIndex < activeSequence.Lines.Count
                ? activeSequence.Lines[lineIndex] : null;

        private void Awake()
        {
            if (Instance != null && Instance != this)
            {
                Debug.LogError("A second DialogueManager was found. Only one is allowed per scene.", this);
                enabled = false;
                return;
            }
            Instance = this;
        }

        private void OnDestroy()
        {
            if (Instance == this) Instance = null;
        }

        public bool Begin(DialogueSequence sequence)
        {
            if (sequence == null || sequence.Lines == null || sequence.Lines.Count == 0)
            {
                Debug.LogWarning("Cannot start an empty dialogue sequence.", this);
                return false;
            }

            activeSequence = sequence;
            lineIndex = 0;
            PublishCurrentLine();
            return true;
        }

        public void Advance()
        {
            if (!IsPlaying) return;

            lineIndex++;
            if (lineIndex >= activeSequence.Lines.Count)
            {
                activeSequence = null;
                lineIndex = -1;
                DialogueEnded?.Invoke();
                return;
            }

            PublishCurrentLine();
        }

        public void End()
        {
            if (!IsPlaying) return;
            activeSequence = null;
            lineIndex = -1;
            DialogueEnded?.Invoke();
        }

        private void PublishCurrentLine()
        {
            LineChanged?.Invoke(CurrentLine, lineIndex + 1, activeSequence.Lines.Count);
        }
    }
}