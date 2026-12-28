using System;
using System.Collections.Generic;
using UnityEngine;

namespace Supercell.Dialogue
{
    [Serializable]
    public sealed class DialogueLine
    {
        [SerializeField] private string speaker = "EMERSON";
        [TextArea(2, 5)]
        [SerializeField] private string text = "";

        public string Speaker => speaker;
        public string Text => text;
    }

    /// <summary>Reusable, Inspector-authored dialogue content for story interactions.</summary>
    [CreateAssetMenu(menuName = "SUPERCELL/Dialogue Sequence", fileName = "Dialogue_")]
    public sealed class DialogueSequence : ScriptableObject
    {
        [SerializeField] private string sequenceId = "diamond_first_meeting";
        [SerializeField] private List<DialogueLine> lines = new List<DialogueLine>();

        public string SequenceId => sequenceId;
        public IReadOnlyList<DialogueLine> Lines => lines;
    }
}