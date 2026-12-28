# SUPERCELL — Interface and HUD Production Specification

## Design goal
Create a premium, cinematic Android interface that feels like a finished action-adventure adapted carefully for touch. The UI must be readable, responsive and restrained, never obscuring the world or story performances.

## Visual system
- Primary surfaces: deep navy, charcoal and translucent smoked glass.
- Primary text: high-contrast cool white; secondary text: muted steel grey.
- Supercell active state: electric cyan / blue with restrained glow.
- Story mystery accent: violet used sparingly. Warning: amber. Critical: red only when necessary.
- Typography: bold display face for titles; highly legible sans-serif for gameplay labels and subtitles.
- Motion: short fades, subtle scale transitions and controlled energy pulses.
- Buttons: large touch targets with clear pressed, disabled and cooldown states.

## Main menu
Full-screen cinematic Calder skyline or character scene; SUPERCELL title and Giles Tech mark; Continue, New Game, Settings and Credits. Continue appears only when a valid save exists. Confirm before replacing a save. Use subtle background motion that never blocks input.

## Gameplay HUD
- Upper-left: compact mission label and current objective; objective panel can collapse.
- Upper-right: pause control.
- Lower-left: movement joystick.
- Lower-right: contextual action and ability cluster.
- Right-side free-look region: transparent touch pad behind action buttons in raycast order.
- World-space objective marker: readable distance and direction, with occlusion handling.
- Context prompt near relevant object: TALK, INTERACT or INVESTIGATE.
- Keep subtitle and objective safe zones separate.

## Control cluster
Primary context action; equipped ability; defensive action when unlocked; mobility action; jump when traversal requires it. Do not present locked abilities as usable. Teach abilities when unlocked.

## Dialogue
Use in-world cinematic framing or a portrait, speaker name, one or two subtitle lines, and tap-to-advance feedback. Offer response choices only when meaningful. Subtitle size and backing opacity are configurable. Avoid covering faces and pause safely when app focus is lost.

## Supercell abilities
Show ability name, icon, concise description and unlock state. Show energy cost or cooldown when relevant. Distinguish unlocked, equipped, unavailable and ready states. Avoid clutter and excessive bloom or screen shake.

## Pause
Resume; Restart Checkpoint with confirmation; Settings; Return to Main Menu with confirmation if progress may be lost. Dim and softly blur the world behind the panel.

## Settings
Graphics preset; supported frame-rate preference; camera sensitivity; joystick size and opacity; button layout; subtitle size and backing; music, effects and dialogue volume; vibration; high-contrast prompts; reduced camera shake; restore defaults.

## Mission result
Show mission title, completion state, short narrative summary, earned progression and collected evidence. Offer appropriate continue, replay or menu actions. Avoid invented premium currencies or monetisation in the first offline slice.

## Responsive and accessibility rules
- Use Canvas Scaler with a landscape reference resolution, tuned through device testing.
- Respect Screen.safeArea and Android gesture regions.
- Use EventSystem and explicit raycast ordering so the look pad never blocks action buttons.
- Test comfortable physical touch-target sizes on small phones.
- Maintain readable contrast in bright and dark scenes.
- Test 16:9, 18:9, 19.5:9 and tablet landscape layouts.
- Support adjustable control placement and opacity.
- Never convey essential information by colour alone.

## HUD state rules
Hide or simplify HUD during authored cinematics. Disable gameplay input while menus and dialogue choices are active. Pause gameplay time when pause is open. Clear held-input state on focus changes. Persist settings locally.

## First-playable acceptance tests
1. New player can identify movement and camera controls.
2. Right-side look pad rotates camera while left joystick moves simultaneously.
3. Action buttons receive touches above the look pad.
4. HUD remains inside safe areas on supported aspect ratios.
5. Objective text is readable and does not cover dialogue.
6. Dialogue advances and pauses reliably.
7. Pause/resume preserves mission state.
8. Settings persist after restart.
9. No critical UI element depends on colour alone.
10. Touch targets are tested on a physical Android device.

## Art direction note
Concept artwork is a visual target only. Final character models, logos, UI icons, environments, VFX and audio must be original or properly licensed. Do not present promotional concept art as a finished in-game asset.
