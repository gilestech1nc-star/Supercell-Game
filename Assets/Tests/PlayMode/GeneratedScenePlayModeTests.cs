using System.Collections;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;

namespace GilesTech.Supercell.Tests
{
    public class GeneratedScenePlayModeTests
    {
        [UnityTest]
        public IEnumerator MainMenuAndCalderScenesLoadWithCoreObjects()
        {
            AsyncOperation menuLoad = SceneManager.LoadSceneAsync("MainMenu", LoadSceneMode.Single);
            Assert.IsNotNull(menuLoad, "MainMenu scene should be included in the build settings.");
            yield return menuLoad;

            Assert.IsNotNull(GameObject.Find("SUPERCELL Main Menu Canvas"), "Main menu canvas should load.");
            Assert.IsNotNull(Object.FindAnyObjectByType<Camera>(), "Main menu camera should load.");
            Assert.IsNotNull(Object.FindAnyObjectByType<EventSystem>(), "Main menu event system should load.");

            AsyncOperation calderLoad = SceneManager.LoadSceneAsync("Calder_Vertical_Slice", LoadSceneMode.Single);
            Assert.IsNotNull(calderLoad, "Calder scene should be included in the build settings.");
            yield return calderLoad;

            Assert.IsNotNull(GameObject.Find("Emerson_PlayerRoot"), "Player root should load in Calder.");
            Assert.IsNotNull(GameObject.Find("Diamond_NPC"), "Diamond should load in Calder.");
            Assert.IsNotNull(Object.FindAnyObjectByType<Camera>(), "Gameplay camera should load.");
            Assert.IsNotNull(Object.FindAnyObjectByType<EventSystem>(), "Gameplay event system should load.");
        }
    }
}
