# Environmental Destruction and Reactive Props

## Design intent

Environmental destruction in SUPERCELL is a readable, fictional gameplay response to the Supercell energy phenomenon. It is used for exploration, environmental puzzles and storytelling—not as a simulation of real-world weapons or structural failure.

## First implementation: two-state prop

`DestructibleEnvironmentProp` implements the existing `ISupercellReactive` interface. The Supercell pulse system can therefore discover it through the same overlap-query path used by signal clues and resonance pylons.

The component supports:
- An intact renderer.
- An optional damaged-state visual GameObject.
- An optional blocking collider, disabled when the prop changes state.
- A configurable number of pulse interactions before the state changes.
- One-time break behaviour by default.

The initial Calder greybox uses a simple two-state barrier. The damaged visual is a separate child object, so the scene can be authored without runtime mesh generation or complex physics simulation.

## Unity Inspector setup

1. Add `DestructibleEnvironmentProp` to a world prop with a collider.
2. Assign its intact Renderer.
3. Create a damaged-state child visual and assign it to Damaged Visual.
4. Assign the prop's blocking collider.
5. Set Pulses Required to the desired puzzle threshold.
6. Keep the damaged visual inactive before Play Mode.
7. Confirm the prop's collider is on a layer included in the player's SupercellPulse receiver mask.

## Visual production direction

Final assets should use authored fractured meshes or a small number of prebuilt damaged variants. Avoid runtime mesh cutting on mobile. Debris should be lightweight, short-lived and optional. Keep the objective, player silhouette and subtitles visible during the state change.

## Acceptance checks

- One pulse increments the prop's internal count without prematurely changing state when the threshold is two.
- The required pulse changes the intact visual to the damaged visual.
- The blocking collider is disabled after the change.
- Repeated pulses do not cause errors or duplicate state changes.
- The prop remains readable at the target phone resolution.
- Profile CPU, GPU and overdraw on a physical Android device.

## Current limitation

This is a two-state visual interaction, not a full physics destruction system. It does not generate debris, fracture geometry or persistent world damage across save/load. Those features should be considered only after the first version is validated and measured in Unity.
