#if UNITY_EDITOR
using System.Collections.Generic;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace GilesTech.Supercell.EditorTools
{
    /// <summary>
    /// Adds a cohesive, detailed Calder district art pass to the generated vertical-slice scene.
    /// Decorative geometry is combined by material to keep renderer count manageable on Android.
    /// Run after Build Calder Vertical Slice.
    /// </summary>
    public static class CalderDistrictArtPass
    {
        private const string ScenePath = "Assets/Scenes/Calder_Vertical_Slice.unity";
        private const string MaterialFolder = "Assets/Art/Materials/Calder";
        private static GameObject sourceCubeObject;
        private static Transform ActiveRoot;
        private static readonly List<Mesh> TemporaryMeshes = new List<Mesh>();
        private static readonly Dictionary<Material, List<CombineInstance>> Batches = new Dictionary<Material, List<CombineInstance>>();
        private static Mesh sourceCube;

        [MenuItem("Tools/SUPERCELL/Build Calder District Art Pass")]
        public static void Build()
        {
            if (!Application.isBatchMode && !EditorUtility.DisplayDialog("Calder District Art Pass",
                "Add detailed architecture, street dressing, greenery, signage and lighting to the open Calder scene? Run the base Calder builder first. Existing gameplay objects are preserved.",
                "Build Art Pass", "Cancel")) return;

            if (SceneManager.GetActiveScene().path != ScenePath)
            {
                if (!Application.isBatchMode) EditorUtility.DisplayDialog("Open Calder Scene", "Open Assets/Scenes/Calder_Vertical_Slice.unity first, then run the art pass.", "OK");
                else throw new System.InvalidOperationException("Open the generated Calder scene before the art pass.");
                return;
            }

            GameObject old = GameObject.Find("CALDER DISTRICT ART PASS");
            if (old != null)
            {
                if (!Application.isBatchMode && !EditorUtility.DisplayDialog("Replace Existing Art Pass", "An art pass already exists. Replace only its generated decorative objects?", "Replace", "Cancel")) return;
                Undo.DestroyObjectImmediate(old);
            }

            Batches.Clear();
            TemporaryMeshes.Clear();
            EnsureFolder("Assets", "Art");
            EnsureFolder("Assets/Art", "Materials");
            EnsureFolder("Assets/Art/Materials", "Calder");
            sourceCubeObject = GameObject.CreatePrimitive(PrimitiveType.Cube);
            sourceCube = sourceCubeObject.GetComponent<MeshFilter>().sharedMesh;
            GameObject root = new GameObject("CALDER DISTRICT ART PASS");
            ActiveRoot = root.transform;
            Undo.RegisterCreatedObjectUndo(root, "Build Calder District Art Pass");

            Material plaster = Mat("M_Calder_Art_Warm_Plaster", new Color(0.47f, 0.43f, 0.36f));
            Material pale = Mat("M_Calder_Art_Light_Concrete", new Color(0.62f, 0.60f, 0.53f));
            Material dark = Mat("M_Calder_Art_Graphite", new Color(0.055f, 0.075f, 0.09f));
            Material glass = Mat("M_Calder_Art_Window_Glass", new Color(0.075f, 0.19f, 0.24f), true);
            Material metal = Mat("M_Calder_Art_Painted_Metal", new Color(0.12f, 0.20f, 0.22f));
            Material warm = Mat("M_Calder_Art_Warm_Light", new Color(0.95f, 0.56f, 0.22f), true);
            Material cyan = Mat("M_Calder_Art_Signal_Cyan", new Color(0.08f, 0.66f, 0.83f), true);
            Material green = Mat("M_Calder_Art_Leaf_Green", new Color(0.12f, 0.25f, 0.16f));
            Material soil = Mat("M_Calder_Art_Planter", new Color(0.22f, 0.20f, 0.16f));
            Material road = Mat("M_Calder_Art_Road_Marking", new Color(0.70f, 0.68f, 0.57f));

            BuildResidentialFacade(-11f, 4f, 12f, 8f, 8f, 8f, plaster, pale, dark, glass, metal, warm);
            BuildResidentialFacade(12f, 5f, 21f, 9f, 10f, 10f, dark, pale, dark, glass, metal, warm);
            BuildShopfront(-7.2f, 0f, 23.5f, plaster, dark, glass, metal, warm, cyan);
            BuildStreetLayer(root.transform, green, soil, metal, warm, cyan, road);
            BuildTransitShelterDetails(root.transform, dark, pale, glass, metal, cyan);
            BuildRooftopSilhouette(root.transform, dark, metal, pale);
            BuildUtilityCables(root.transform, dark, metal);
            BuildRoadAndPavementDetails(root.transform, road, pale, dark);
            BuildDistrictSignage(root.transform, dark, pale, cyan, warm);
            // Use committed original models where available; retain procedural fallbacks otherwise.
            PlaceImportedProp("Calder_Kiosk_07", root.transform, new Vector3(5.4f, 0f, 33f),
                Quaternion.identity, new Vector3(0.82f, 0.82f, 0.82f));
            PlaceImportedProp("Calder_Rooftop_AC", root.transform, new Vector3(-11f, 8.05f, 12f),
                Quaternion.identity, Vector3.one);
            PlaceImportedProp("Calder_Water_Tank", root.transform, new Vector3(12f, 10.05f, 21f),
                Quaternion.identity, Vector3.one);

            foreach (KeyValuePair<Material, List<CombineInstance>> pair in Batches)
            {
                if (pair.Value.Count == 0) continue;
                // Choose the index format from the real source-mesh vertex total.
                // A fixed estimate per instance can overflow when a batch contains
                // meshes with different vertex counts (for example, spheres and cubes).
                long combinedVertexCount = 0;
                for (int i = 0; i < pair.Value.Count; i++)
                {
                    if (pair.Value[i].mesh != null)
                        combinedVertexCount += pair.Value[i].mesh.vertexCount;
                }

                Mesh mesh = new Mesh { name = pair.Key.name + "_Combined" };
                mesh.indexFormat = combinedVertexCount > 65535
                    ? UnityEngine.Rendering.IndexFormat.UInt32
                    : UnityEngine.Rendering.IndexFormat.UInt16;
                mesh.CombineMeshes(pair.Value.ToArray(), true, true, false);
                mesh.RecalculateBounds();
                GameObject batch = new GameObject(pair.Key.name + " Batch", typeof(MeshFilter), typeof(MeshRenderer));
                batch.transform.SetParent(root.transform, false);
                batch.GetComponent<MeshFilter>().sharedMesh = mesh;
                batch.GetComponent<MeshRenderer>().sharedMaterial = pair.Key;
                batch.isStatic = true;
            }

            for (int i = 0; i < TemporaryMeshes.Count; i++)
                if (TemporaryMeshes[i] != null) Object.DestroyImmediate(TemporaryMeshes[i]);
            TemporaryMeshes.Clear();
            DestroyImmediate(sourceCubeObject);
            sourceCubeObject = null;
            sourceCube = null;
            ActiveRoot = null;
            Batches.Clear();
            EditorSceneManager.MarkSceneDirty(SceneManager.GetActiveScene());
            EditorSceneManager.SaveScene(SceneManager.GetActiveScene());
            AssetDatabase.SaveAssets();
            Debug.Log("[SUPERCELL] Calder district art pass created. Review scale, occlusion and frame time in Unity before Android sign-off.");
            if (!Application.isBatchMode) EditorUtility.DisplayDialog("Calder Art Pass Created",
                "The detailed district pass has been added while preserving gameplay systems. Inspect the scene in Scene and Game view, then run the Calder validator and Play Mode route test.",
                "OK");
        }

        private static void BuildResidentialFacade(float x, float y, float z, float width, float height, float depth,
            Material facade, Material trim, Material shadow, Material windows, Material rails, Material interiorLight)
        {
            float front = z - depth * 0.5f - 0.035f;
            float baseY = y - height * 0.5f;
            // Recessed-looking window panels, lintels, sill bands and balcony rails.
            int floors = Mathf.Max(2, Mathf.RoundToInt(height / 2.5f));
            int columns = Mathf.Max(2, Mathf.RoundToInt(width / 2.25f));
            float floorHeight = height / floors;
            float cellWidth = width / columns;
            for (int f = 0; f < floors; f++)
            for (int c = 0; c < columns; c++)
            {
                float wx = x - width * 0.5f + cellWidth * (c + 0.5f);
                float wy = baseY + floorHeight * (f + 0.55f);
                float ww = cellWidth * 0.52f;
                float wh = floorHeight * 0.43f;
                AddBox(wx, wy, front, ww + 0.14f, wh + 0.14f, 0.10f, shadow);
                AddBox(wx, wy, front - 0.065f, ww, wh, 0.035f, windows);
                AddBox(wx, wy - wh * 0.58f, front - 0.12f, ww + 0.28f, 0.10f, 0.20f, trim);
                AddBox(wx, wy + wh * 0.58f, front - 0.12f, ww + 0.28f, 0.10f, 0.20f, trim);
                AddBox(wx, wy, front - 0.13f, 0.055f, wh + 0.12f, 0.18f, rails);
                if ((f + c) % 4 == 1)
                    AddBox(wx, wy, front - 0.10f, ww * 0.76f, wh * 0.76f, 0.02f, interiorLight);
                if (f > 0 && c % 2 == 0)
                {
                    AddBox(wx, wy - wh * 0.72f, front - 0.42f, ww + 0.36f, 0.07f, 0.85f, rails);
                    AddBox(wx - ww * 0.42f, wy - wh * 0.46f, front - 0.42f, 0.055f, wh * 0.48f, 0.80f, rails);
                    AddBox(wx + ww * 0.42f, wy - wh * 0.46f, front - 0.42f, 0.055f, wh * 0.48f, 0.80f, rails);
                }
            }

            for (int f = 1; f < floors; f++)
                AddBox(x, baseY + f * floorHeight, front - 0.10f, width + 0.18f, 0.12f, 0.20f, trim);

            // Roof parapet and service details.
            AddBox(x, baseY + height + 0.18f, z, width + 0.35f, 0.36f, depth + 0.35f, trim);
            AddBox(x, baseY + height + 0.42f, z, width * 0.38f, 0.12f, depth * 0.32f, shadow);
            AddBox(x - width * 0.28f, baseY + height + 0.52f, z, 0.75f, 0.28f, 0.75f, rails);
        }

        private static void BuildShopfront(float x, float y, float z, Material wall, Material dark, Material glass,
            Material metal, Material warm, Material cyan)
        {
            AddBox(x, 1.65f, z, 5.0f, 3.3f, 0.35f, wall);
            AddBox(x, 1.45f, z - 0.22f, 4.55f, 2.45f, 0.08f, dark);
            AddBox(x, 1.42f, z - 0.28f, 4.15f, 2.10f, 0.05f, glass);
            AddBox(x, 2.78f, z - 0.42f, 5.05f, 0.38f, 0.55f, metal);
            AddBox(x, 2.80f, z - 0.72f, 3.7f, 0.06f, 0.04f, cyan);
            AddBox(x - 2.0f, 1.35f, z - 0.38f, 0.12f, 2.55f, 0.25f, metal);
            AddBox(x + 2.0f, 1.35f, z - 0.38f, 0.12f, 2.55f, 0.25f, metal);
            AddBox(x, 0.24f, z - 0.42f, 4.5f, 0.22f, 0.85f, dark);
            AddBox(x - 1.35f, 3.02f, z - 0.46f, 0.06f, 0.34f, 0.06f, warm);
            AddBox(x + 1.35f, 3.02f, z - 0.46f, 0.06f, 0.34f, 0.06f, warm);
            AddSignText("KIOSK 07", new Vector3(x, 2.80f, z - 0.755f), Quaternion.identity, 0.20f, new Color(0.78f, 0.91f, 0.94f));
        }

        private static void BuildStreetLayer(Transform root, Material leaves, Material planter, Material metal,
            Material warm, Material cyan, Material road)
        {
            // Repeated but varied planters and street trees.
            Vector3[] treePositions = {
                new Vector3(-8.4f,0f,7.5f), new Vector3(8.8f,0f,12.5f),
                new Vector3(-8.8f,0f,20.5f), new Vector3(8.2f,0f,29f)
            };
            bool hasImportedPlanter = AssetDatabase.LoadAssetAtPath<GameObject>(
                "Assets/Prefabs/Environment/Calder_Planter.prefab") != null;
            for (int i = 0; i < treePositions.Length; i++)
            {
                Vector3 p = treePositions[i];
                if (hasImportedPlanter)
                    PlaceImportedProp("Calder_Planter", root, p, Quaternion.identity, Vector3.one);
                else
                {
                    AddBox(p.x, 0.38f, p.z, 1.65f, 0.76f, 1.35f, planter);
                    AddBox(p.x, 0.82f, p.z, 1.38f, 0.10f, 1.10f, metal);
                }
                AddCylinder(p.x, 2.1f, p.z, 0.17f, 2.5f, metal);
                AddSphere(p.x, 3.65f, p.z, 1.0f, leaves);
                AddSphere(p.x - 0.48f, 3.35f, p.z + 0.18f, 0.65f, leaves);
                AddSphere(p.x + 0.45f, 3.42f, p.z - 0.22f, 0.68f, leaves);
            }

            // Benches, bins and utility cabinets add everyday human scale.
            for (int i = 0; i < 3; i++)
            {
                float x = i % 2 == 0 ? -6.2f : 6.2f;
                float z = 10f + i * 7.5f;
                bool hasImportedBench = AssetDatabase.LoadAssetAtPath<GameObject>(
                    "Assets/Prefabs/Environment/Calder_Transit_Bench.prefab") != null;
                if (hasImportedBench)
                    PlaceImportedProp("Calder_Transit_Bench", root, new Vector3(x, 0f, z), Quaternion.identity, Vector3.one);
                else
                {
                    AddBox(x, 0.58f, z, 1.65f, 0.14f, 0.48f, metal);
                    AddBox(x, 0.94f, z + 0.18f, 1.65f, 0.62f, 0.12f, metal);
                    AddBox(x - 0.62f, 0.28f, z, 0.12f, 0.55f, 0.12f, planter);
                    AddBox(x + 0.62f, 0.28f, z, 0.12f, 0.55f, 0.12f, planter);
                }
                AddBox(x + 1.45f, 0.65f, z + 0.25f, 0.55f, 1.30f, 0.55f, metal);
                AddBox(x + 1.45f, 1.34f, z - 0.04f, 0.32f, 0.12f, 0.04f, cyan);
            }

            // Warm practical lamps are sparse accents, not neon clutter.
            for (int i = 0; i < 4; i++)
            {
                float x = i % 2 == 0 ? -7.5f : 7.5f;
                float z = 8f + i * 7f;
                bool hasImportedStreetlight = AssetDatabase.LoadAssetAtPath<GameObject>(
                    "Assets/Prefabs/Environment/Calder_Streetlight.prefab") != null;
                if (hasImportedStreetlight)
                    PlaceImportedProp("Calder_Streetlight", root, new Vector3(x, 0f, z),
                        Quaternion.Euler(0f, x > 0f ? 180f : 0f, 0f), Vector3.one);
                else
                {
                    AddBox(x, 4.25f, z, 0.13f, 4.5f, 0.13f, metal);
                    AddBox(x + (x < 0 ? 0.42f : -0.42f), 4.35f, z, 0.95f, 0.10f, 0.12f, metal);
                    AddBox(x + (x < 0 ? 0.80f : -0.80f), 4.24f, z, 0.22f, 0.12f, 0.22f, warm);
                }
            }
        }

        private static void PlaceImportedProp(string prefabName, Transform parent, Vector3 position,
            Quaternion rotation, Vector3 scale)
        {
            string path = "Assets/Prefabs/Environment/" + prefabName + ".prefab";
            GameObject prefab = AssetDatabase.LoadAssetAtPath<GameObject>(path);
            if (prefab == null) return;

            GameObject instance = PrefabUtility.InstantiatePrefab(prefab) as GameObject;
            if (instance == null) return;
            instance.name = prefabName + "_Imported";
            instance.transform.SetParent(parent, false);
            instance.transform.localPosition = position;
            instance.transform.localRotation = rotation;
            instance.transform.localScale = scale;
            instance.isStatic = true;
            Undo.RegisterCreatedObjectUndo(instance, "Place imported Calder prop");
        }

        private static void BuildTransitShelterDetails(Transform root, Material dark, Material pale,
            Material glass, Material metal, Material cyan)
        {
            AddBox(1f, 1.55f, 24.85f, 7.4f, 2.9f, 0.12f, glass);
            AddBox(1f, 1.52f, 24.75f, 7.65f, 0.12f, 0.22f, metal);
            AddBox(-2.6f, 1.55f, 24.8f, 0.18f, 3.0f, 0.24f, metal);
            AddBox(4.6f, 1.55f, 24.8f, 0.18f, 3.0f, 0.24f, metal);
            AddBox(1f, 0.62f, 25.0f, 5.8f, 0.16f, 0.58f, pale);
            AddBox(1f, 2.8f, 24.65f, 3.2f, 0.42f, 0.12f, dark);
            AddBox(1f, 2.8f, 24.55f, 2.4f, 0.07f, 0.04f, cyan);
            AddBox(4.1f, 2.0f, 24.58f, 0.65f, 1.0f, 0.08f, dark);
            AddBox(4.1f, 2.0f, 24.50f, 0.52f, 0.78f, 0.035f, cyan);
            AddSignText("CALDER TRANSIT", new Vector3(1f, 2.79f, 24.48f), Quaternion.identity, 0.15f, new Color(0.78f, 0.91f, 0.94f));
        }

        private static void BuildRooftopSilhouette(Transform root, Material dark, Material metal, Material pale)
        {
            for (int i = 0; i < 7; i++)
            {
                float x = -14f + i * 4.5f;
                float z = 34f + (i % 2) * 2f;
                AddCylinder(x, 15.4f + (i % 3), z, 0.85f, 0.22f, dark);
                AddCylinder(x, 15.65f + (i % 3), z, 0.66f, 0.18f, pale);
                AddBox(x + 1.2f, 15.5f + (i % 3), z, 0.18f, 1.0f, 0.18f, metal);
                AddBox(x + 1.2f, 16.05f + (i % 3), z, 1.0f, 0.08f, 0.65f, metal);
            }
        }

        private static void BuildUtilityCables(Transform root, Material dark, Material metal)
        {
            // Fine overhead lines are represented as slender segments, avoiding expensive rope simulation.
            for (int i = 0; i < 5; i++)
            {
                float z = 9f + i * 4.4f;
                Vector3 a = new Vector3(-9f, 6.2f + (i % 2) * 0.25f, z);
                Vector3 b = new Vector3(9f, 5.7f + (i % 2) * 0.25f, z + 2.8f);
                Vector3 d = b - a;
                AddSegment((a + b) * 0.5f, d.magnitude, 0.035f, Quaternion.LookRotation(d.normalized), dark);
            }
            AddBox(-8.7f, 5.0f, 13f, 0.12f, 5.8f, 0.12f, metal);
            AddBox(8.7f, 5.0f, 21f, 0.12f, 5.8f, 0.12f, metal);
        }

        private static void BuildRoadAndPavementDetails(Transform root, Material marking, Material curb, Material dark)
        {
            AddBox(0f, 0.025f, 20.5f, 15.6f, 0.05f, 31f, dark);
            for (int i = 0; i < 8; i++)
            {
                float z = 6f + i * 3.8f;
                AddBox(0f, 0.06f, z, 0.12f, 0.02f, 1.7f, marking);
            }
            AddBox(-8.0f, 0.10f, 20.5f, 0.34f, 0.20f, 31f, curb);
            AddBox(8.0f, 0.10f, 20.5f, 0.34f, 0.20f, 31f, curb);
            AddBox(-8.7f, 0.14f, 20.5f, 0.95f, 0.28f, 31f, dark);
            AddBox(8.7f, 0.14f, 20.5f, 0.95f, 0.28f, 31f, dark);
        }

        private static void BuildDistrictSignage(Transform root, Material dark, Material pale, Material cyan, Material warm)
        {
            AddBox(-5.0f, 3.55f, 14.55f, 2.2f, 0.85f, 0.18f, dark);
            AddBox(-5.0f, 3.55f, 14.43f, 1.88f, 0.08f, 0.04f, cyan);
            AddBox(5.0f, 2.6f, 18.2f, 0.12f, 5.2f, 0.12f, dark);
            AddBox(5.0f, 4.9f, 18.2f, 2.0f, 0.8f, 0.16f, dark);
            AddBox(5.0f, 4.9f, 18.08f, 1.55f, 0.08f, 0.04f, warm);
            AddBox(-7.4f, 2.1f, 23.7f, 0.12f, 3.8f, 0.12f, dark);
            AddBox(-7.4f, 3.75f, 23.7f, 2.2f, 0.75f, 0.14f, dark);
            AddBox(-7.4f, 3.75f, 23.58f, 1.75f, 0.07f, 0.04f, cyan);
            AddSignText("MARKET 07", new Vector3(-7.4f, 3.72f, 23.49f), Quaternion.identity, 0.17f, new Color(0.82f, 0.88f, 0.84f));
        }

        private static void AddSignText(string value, Vector3 position, Quaternion rotation, float size, Color color)
        {
            GameObject label = new GameObject("Calder Sign — " + value);
            label.transform.position = position;
            label.transform.rotation = rotation;
            if (ActiveRoot != null) label.transform.SetParent(ActiveRoot, true);
            TextMesh text = label.AddComponent<TextMesh>();
            text.text = value;
            text.characterSize = size;
            text.fontSize = 64;
            text.anchor = TextAnchor.MiddleCenter;
            text.alignment = TextAlignment.Center;
            text.color = color;
            text.richText = false;
        }

        private static void AddBox(float x, float y, float z, float sx, float sy, float sz, Material material)
        {
            AddMesh(new Vector3(x, y, z), Quaternion.identity, new Vector3(sx, sy, sz), material);
        }

        private static void AddCylinder(float x, float y, float z, float radius, float height, Material material)
        {
            // Cylinders are built from a low-poly 12-sided mesh, then combined by material.
            const int sides = 12;
            List<Vector3> vertices = new List<Vector3>();
            List<int> triangles = new List<int>();
            for (int i = 0; i < sides; i++)
            {
                float a = i * Mathf.PI * 2f / sides;
                vertices.Add(new Vector3(Mathf.Cos(a) * radius, -height * 0.5f, Mathf.Sin(a) * radius));
                vertices.Add(new Vector3(Mathf.Cos(a) * radius, height * 0.5f, Mathf.Sin(a) * radius));
                int n = i * 2;
                int next = ((i + 1) % sides) * 2;
                triangles.Add(n); triangles.Add(next); triangles.Add(n + 1);
                triangles.Add(n + 1); triangles.Add(next); triangles.Add(next + 1);
            }
            Mesh m = new Mesh { name = "Calder_12_Sided_Cylinder" };
            m.SetVertices(vertices);
            m.SetTriangles(triangles, 0);
            m.RecalculateNormals();
            AddMesh(m, new Vector3(x, y, z), Quaternion.identity, Vector3.one, material);
            TemporaryMeshes.Add(m);
        }

        private static void AddSphere(float x, float y, float z, float diameter, Material material)
        {
            GameObject temp = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            Mesh mesh = temp.GetComponent<MeshFilter>().sharedMesh;
            // Unity's built-in sphere has a two-unit diameter at scale 1.
            // Convert the requested world-space diameter to the correct scale.
            AddMesh(mesh, new Vector3(x, y, z), Quaternion.identity, Vector3.one * (diameter * 0.5f), material);
            Object.DestroyImmediate(temp);
        }

        private static void AddSegment(Vector3 center, float length, float thickness, Quaternion rotation, Material material)
        {
            AddMesh(sourceCube, center, rotation, new Vector3(thickness, thickness, length), material);
        }

        private static void AddMesh(Vector3 position, Quaternion rotation, Vector3 scale, Material material)
        {
            AddMesh(sourceCube, position, rotation, scale, material);
        }

        private static void AddMesh(Mesh mesh, Vector3 position, Quaternion rotation, Vector3 scale, Material material)
        {
            if (!Batches.TryGetValue(material, out List<CombineInstance> list))
            {
                list = new List<CombineInstance>();
                Batches.Add(material, list);
            }
            Matrix4x4 matrix = Matrix4x4.TRS(position, rotation, scale);
            list.Add(new CombineInstance { mesh = mesh, transform = matrix });
        }

        private static Material Mat(string name, Color color, bool emission = false)
        {
            string path = MaterialFolder + "/" + name + ".mat";
            Material existing = AssetDatabase.LoadAssetAtPath<Material>(path);
            if (existing != null) return existing;

            Shader shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) shader = Shader.Find("Standard");
            Material material = new Material(shader) { name = name, color = color };
            if (emission && material.HasProperty("_EmissionColor"))
            {
                material.EnableKeyword("_EMISSION");
                material.SetColor("_EmissionColor", color * 1.2f);
            }
            AssetDatabase.CreateAsset(material, path);
            return material;
        }

        private static void EnsureFolder(string parent, string child)
        {
            string path = parent + "/" + child;
            if (!AssetDatabase.IsValidFolder(path)) AssetDatabase.CreateFolder(parent, child);
        }

        private static void DestroyImmediate(GameObject go)
        {
            if (go != null) Object.DestroyImmediate(go);
        }
    }
}
#endif
