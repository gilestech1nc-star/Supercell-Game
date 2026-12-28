#if UNITY_EDITOR
using System;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Creates three original, royalty-free-by-authorship prototype score beds
    /// using built-in synthesis. These are editable starting points, not a
    /// substitute for final music composition and mix review.
    /// </summary>
    public static class SupercellProceduralSoundtrackGenerator
    {
        private const int SampleRate = 44100;
        private const string Folder = "Assets/Audio/Generated";

        [MenuItem("Tools/SUPERCELL/Generate Free Prototype Soundtrack")]
        public static void Generate()
        {
            EnsureFolder("Assets", "Audio");
            EnsureFolder("Assets/Audio", "Generated");

            WriteTrack("SUPERCELL_Menu_SignalInTheDark.wav", 48f, 82f, TrackKind.Menu);
            WriteTrack("SUPERCELL_Calder_CityBeforeDawn.wav", 48f, 94f, TrackKind.Exploration);
            WriteTrack("SUPERCELL_Signal_Resonance.wav", 24f, 108f, TrackKind.Resonance);

            AssetDatabase.Refresh();
            EditorUtility.DisplayDialog("SUPERCELL Prototype Music",
                "Generated three original synthesised WAV score beds in " + Folder +
                ". Listen, mix and review them before shipping. These are prototype compositions, not final mastered soundtrack tracks.",
                "OK");
        }

        private enum TrackKind { Menu, Exploration, Resonance }

        private static void WriteTrack(string fileName, float seconds, float bpm, TrackKind kind)
        {
            int frames = Mathf.CeilToInt(seconds * SampleRate);
            float[] left = new float[frames];
            float[] right = new float[frames];
            float beat = 60f / bpm;
            float[] scale = kind == TrackKind.Resonance
                ? new[] { 110f, 130.81f, 164.81f, 196f, 220f, 261.63f }
                : new[] { 110f, 130.81f, 146.83f, 164.81f, 196f, 220f, 246.94f };

            for (int i = 0; i < frames; i++)
            {
                float t = i / (float)SampleRate;
                float bar = t / (beat * 4f);
                int chord = Mathf.FloorToInt(bar) % 4;
                float chordRoot = scale[(chord * 2) % scale.Length];
                float pad = 0f;
                pad += Tone(t, chordRoot, 0.12f, 0.13f);
                pad += Tone(t, chordRoot * 1.5f, 0.065f, 0.27f);
                pad += Tone(t, chordRoot * 2f, 0.035f, 0.41f);
                pad += Tone(t, chordRoot * 2.52f, 0.018f, 0.58f);

                float pulsePhase = (t % beat) / beat;
                float pulseEnv = Mathf.Exp(-pulsePhase * (kind == TrackKind.Resonance ? 8f : 5f));
                float pulse = Mathf.Sin(2f * Mathf.PI * (chordRoot * 0.5f) * t) * pulseEnv;
                float bass = Mathf.Sin(2f * Mathf.PI * (chordRoot * 0.5f) * t) * 0.12f;

                int step = Mathf.FloorToInt(t / (beat * 0.5f));
                int noteIndex = (step + chord * 2) % scale.Length;
                float melodyFreq = scale[noteIndex] * (kind == TrackKind.Exploration ? 2f : 3f);
                float notePhase = (t % (beat * 0.5f)) / (beat * 0.5f);
                float noteEnv = Mathf.Pow(Mathf.Clamp01(1f - notePhase), 2f);
                float melody = Mathf.Sin(2f * Mathf.PI * melodyFreq * t) * noteEnv * (kind == TrackKind.Resonance ? 0.10f : 0.045f);

                float movement = kind == TrackKind.Exploration
                    ? 0.035f * Mathf.Sin(2f * Mathf.PI * 0.08f * t)
                    : 0.018f * Mathf.Sin(2f * Mathf.PI * 0.045f * t);
                float sample = (pad + pulse * (kind == TrackKind.Resonance ? 0.10f : 0.045f) + bass + melody) * (0.82f + movement);

                // Gentle fade at both ends to avoid abrupt file edges.
                float fadeIn = Mathf.Clamp01(t / 1.8f);
                float fadeOut = Mathf.Clamp01((seconds - t) / 2.2f);
                sample *= Mathf.Min(fadeIn, fadeOut);
                sample = Mathf.Clamp(sample * 0.62f, -0.95f, 0.95f);

                float pan = 0.12f * Mathf.Sin(2f * Mathf.PI * 0.035f * t);
                left[i] = sample * (1f - pan);
                right[i] = sample * (1f + pan);
            }

            string path = Folder + "/" + fileName;
            using (FileStream stream = new FileStream(path, FileMode.Create, FileAccess.Write))
            using (BinaryWriter writer = new BinaryWriter(stream))
            {
                int dataBytes = frames * 4;
                writer.Write(System.Text.Encoding.ASCII.GetBytes("RIFF"));
                writer.Write(36 + dataBytes);
                writer.Write(System.Text.Encoding.ASCII.GetBytes("WAVE"));
                writer.Write(System.Text.Encoding.ASCII.GetBytes("fmt "));
                writer.Write(16);
                writer.Write((short)1);
                writer.Write((short)2);
                writer.Write(SampleRate);
                writer.Write(SampleRate * 4);
                writer.Write((short)4);
                writer.Write((short)16);
                writer.Write(System.Text.Encoding.ASCII.GetBytes("data"));
                writer.Write(dataBytes);
                for (int i = 0; i < frames; i++)
                {
                    writer.Write((short)(left[i] * short.MaxValue));
                    writer.Write((short)(right[i] * short.MaxValue));
                }
            }
        }

        private static float Tone(float time, float frequency, float amplitude, float phaseOffset)
        {
            float slow = 0.78f + 0.22f * Mathf.Sin(2f * Mathf.PI * 0.035f * time + phaseOffset);
            return Mathf.Sin(2f * Mathf.PI * frequency * time + phaseOffset) * amplitude * slow;
        }

        private static void EnsureFolder(string parent, string child)
        {
            string path = parent + "/" + child;
            if (!AssetDatabase.IsValidFolder(path)) AssetDatabase.CreateFolder(parent, child);
        }
    }
}
#endif
