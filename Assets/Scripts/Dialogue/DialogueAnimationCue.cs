using System;
using UnityEngine;

namespace Supercell.Dialogue
{
    /// <summary>Plays a character's authored talk gesture when their dialogue line is active.</summary>
    public sealed class DialogueAnimationCue : MonoBehaviour
    {
        [SerializeField] private Animator animator;
        [SerializeField] private string speakerId = "DIAMOND";
        [SerializeField] private string talkTrigger = "Talk";

        private DialogueManager subscribedManager;
        private int talkHash;

        private void Awake()
        {
            if (animator == null) animator = GetComponentInChildren<Animator>(true);
            talkHash = Animator.StringToHash(talkTrigger);
        }

        private void OnEnable()
        {
            Subscribe();
        }

        private void Start()
        {
            // Start runs after scene Awake calls, so it also covers manager creation order.
            Subscribe();
        }

        private void OnDisable()
        {
            Unsubscribe();
            if (animator != null) animator.ResetTrigger(talkHash);
        }

        private void Subscribe()
        {
            DialogueManager manager = DialogueManager.Instance;
            if (manager == null || manager == subscribedManager) return;
            Unsubscribe();
            subscribedManager = manager;
            subscribedManager.LineChanged += HandleLineChanged;
            subscribedManager.DialogueEnded += HandleDialogueEnded;
        }

        private void Unsubscribe()
        {
            if (subscribedManager == null) return;
            subscribedManager.LineChanged -= HandleLineChanged;
            subscribedManager.DialogueEnded -= HandleDialogueEnded;
            subscribedManager = null;
        }

        private void HandleLineChanged(DialogueLine line, int lineNumber, int totalLines)
        {
            if (animator == null || line == null) return;
            if (string.Equals(line.Speaker, speakerId, StringComparison.OrdinalIgnoreCase))
                animator.SetTrigger(talkHash);
            else
                animator.ResetTrigger(talkHash);
        }

        private void HandleDialogueEnded()
        {
            if (animator != null) animator.ResetTrigger(talkHash);
        }
    }
}
