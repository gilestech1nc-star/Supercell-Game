#if UNITY_EDITOR
using System.IO;
using UnityEditor;
using UnityEngine;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Generates a clean, original square app icon without external art dependencies.
    /// Run Tools/SUPERCELL/Generate Brand Icon. Review the output before release.
    /// </summary>
    public static class SupercellBrandingGenerator
    {
        private const int Size = 512;
        private const string OutputFolder = "Assets/Art/Branding/Generated";
        private const string OutputPath = OutputFolder + "/SUPERCELL_AppIcon_512.png";

        [MenuItem("Tools/SUPERCELL/Generate Brand Icon")]
        public static void Generate()
        {
            EnsureFolder("Assets", "Art");
            EnsureFolder("Assets/Art", "Branding");
            EnsureFolder("Assets/Art/Branding", "Generated");

            Texture2D texture = new Texture2D(Size, Size, TextureFormat.RGBA32, false);
            texture.name = "SUPERCELL App Icon";
            Color background = new Color(0.018f, 0.035f, 0.065f, 1f);
            Color cyan = new Color(0.12f, 0.83f, 1f, 1f);
            Color pale = new Color(0.78f, 0.96f, 1f, 1f);

            for (int y = 0; y < Size; y++)
            for (int x = 0; x < Size; x++)
            {
                float nx = (x - 255.5f) / 255.5f;
                float ny = (y - 255.5f) / 255.5f;
                float radius = Mathf.Sqrt(nx * nx + ny * ny);
                float vignette = Mathf.Clamp01(1f - radius * 0.42f);
                texture.SetPixel(x, y, background * vignette);
            }

            // A single quiet hexagonal frame gives the icon a stable silhouette.
            DrawThickLine(texture, new Vector2(255f, 74f), new Vector2(413f, 165f), 3f, new Color(0.10f, 0.34f, 0.48f, 0.9f));
            DrawThickLine(texture, new Vector2(413f, 165f), new Vector2(413f, 347f), 3f, new Color(0.10f, 0.34f, 0.48f, 0.9f));
            DrawThickLine(texture, new Vector2(413f, 347f), new Vector2(255f, 438f), 3f, new Color(0.10f, 0.34f, 0.48f, 0.9f));
            DrawThickLine(texture, new Vector2(255f, 438f), new Vector2(97f, 347f), 3f, new Color(0.10f, 0.34f, 0.48f, 0.9f));
            DrawThickLine(texture, new Vector2(97f, 347f), new Vector2(97f, 165f), 3f, new Color(0.10f, 0.34f, 0.48f, 0.9f));
            DrawThickLine(texture, new Vector2(97f, 165f), new Vector2(255f, 74f), 3f, new Color(0.10f, 0.34f, 0.48f, 0.9f));

            // One bold geometric signal crest, kept simple for launcher readability.
            DrawThickLine(texture, new Vector2(322f, 337f), new Vector2(198f, 337f), 24f, pale);
            DrawThickLine(texture, new Vector2(198f, 337f), new Vector2(160f, 299f), 24f, pale);
            DrawThickLine(texture, new Vector2(160f, 299f), new Vector2(160f, 212f), 24f, pale);
            DrawThickLine(texture, new Vector2(160f, 212f), new Vector2(198f, 174f), 24f, pale);
            DrawThickLine(texture, new Vector2(198f, 174f), new Vector2(322f, 174f), 24f, pale);
            DrawThickLine(texture, new Vector2(322f, 174f), new Vector2(350f, 202f), 24f, pale);
            DrawThickLine(texture, new Vector2(350f, 202f), new Vector2(350f, 250f), 24f, pale);
            DrawThickLine(texture, new Vector2(350f, 250f), new Vector2(270f, 250f), 24f,  pale);
            DrawThickLine(texture, new Vector2(270f, 250f), new Vector2(270f, 278f), 24f, cyan);

            DrawDisc(texture, 255.5f, 255.5f, 7f, cyan);
            texture.Apply(false, false);
            File.WriteAllBytes(OutputPath, texture.EncodeToPNG());
            Object.DestroyImmediate(texture);
            AssetDatabase.Refresh();

            TextureImporter importer = AssetImporter.GetAtPath(OutputPath) as TextureImporter;
            if (importer != null)
            {
                importer.textureType = TextureImporterType.Sprite;
                importer.spriteImportMode = SpriteImportMode.Single;
                importer.mipmapEnabled = false;
                importer.alphaIsTransparency = true;
                importer.SaveAndReimport();
            }

            EditorUtility.DisplayDialog("SUPERCELL Brand Icon Generated",
                "Created " + OutputPath + "\n\nReview it at launcher size, then assign it in Project Settings > Player > Android > Icon. Create adaptive foreground/background variants before store submission.",
                "OK");
        }

        private static void EnsureFolder(string parent, string child)
        {
            string path = parent + "/" + child;
            if (!AssetDatabase.IsValidFolder(path)) AssetDatabase.CreateFolder(parent, child);
        }

        private static void DrawRing(Texture2D t, float cx, float cy, float radius, float thickness, Color color)
        {
            int min = Mathf.FloorToInt(radius - thickness - 1f);
            int max = Mathf.CeilToInt(radius + thickness + 1f);
            for (int y = Mathf.Max(0, (int)cy - max); y <= Mathf.Min(Size - 1, (int)cy + max); y++)
            for (int x = Mathf.Max(0, (int)cx - max); x <= Mathf.Min(Size - 1, (int)cx + max); x++)
            {
                float d = Vector2.Distance(new Vector2(x, y), new Vector2(cx, cy));
                if (Mathf.Abs(d - radius) <= thickness * 0.5f) Blend(t, x, y, color);
            }
        }

        private static void DrawArc(Texture2D t, float cx, float cy, float radius, float start, float end, float thickness, Color color)
        {
            for (float a = start; a <= end; a += 0.35f)
            {
                float rad = a * Mathf.Deg2Rad;
                DrawDisc(t, cx + Mathf.Cos(rad) * radius, cy + Mathf.Sin(rad) * radius, thickness * 0.5f, color);
            }
        }

        private static void DrawThickLine(Texture2D t, Vector2 a, Vector2 b, float width, Color color)
        {
            int steps = Mathf.CeilToInt(Vector2.Distance(a, b));
            for (int i = 0; i <= steps; i++)
                DrawDisc(t, Mathf.Lerp(a.x, b.x, i / (float)steps), Mathf.Lerp(a.y, b.y, i / (float)steps), width * 0.5f, color);
        }

        private static void DrawDisc(Texture2D t, float cx, float cy, float radius, Color color)
        {
            int r = Mathf.CeilToInt(radius);
            for (int y = Mathf.Max(0, (int)cy - r); y <= Mathf.Min(Size - 1, (int)cy + r); y++)
            for (int x = Mathf.Max(0, (int)cx - r); x <= Mathf.Min(Size - 1, (int)cx + r); x++)
                if ((x - cx) * (x - cx) + (y - cy) * (y - cy) <= radius * radius) Blend(t, x, y, color);
        }

        private static void Blend(Texture2D t, int x, int y, Color source)
        {
            Color dest = t.GetPixel(x, y);
            float a = Mathf.Clamp01(source.a);
            t.SetPixel(x, y, new Color(
                dest.r * (1f - a) + source.r * a,
                dest.g * (1f - a) + source.g * a,
                dest.b * (1f - a) + source.b * a, 1f));
        }
    }
}
#endif
