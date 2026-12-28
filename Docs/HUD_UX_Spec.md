# SUPERCELL — HUD and UX Specification

## Visual direction
Premium cinematic science-fiction. Use deep charcoal/navy surfaces, cool white typography and restrained steel tones. Electric cyan/blue communicates active Supercell energy; amber is reserved for caution and red for critical warnings.

## Main menu
- Logo/title treatment and atmospheric background
- Continue (only when a save exists)
- New Game
- Settings
- Credits
- Clear loading and unavailable states

## In-game HUD
- Top-left: mission title and one-line current objective
- Top-right: pause control
- Bottom-left: movement joystick
- Bottom-right: contextual action and ability control
- Compact energy/resource indicator
- Contextual prompts: TALK, INTERACT, CLIMB, INVESTIGATE

## Touch control requirements
- Large comfortable hit areas
- Adjustable joystick size and opacity
- Adjustable button layout and sensitivity
- No overlap with Android system gesture areas
- Clear pressed, disabled and cooldown states
- Support common landscape aspect ratios and safe areas
- Avoid placing essential controls beneath dialogue subtitles

## Dialogue
- Character name and readable subtitle panel
- Tap-to-advance with optional auto-advance setting
- Subtitle size and background opacity options
- Keep important facial animation visible
- Pause dialogue safely when app focus is lost

## Pause menu
Resume, Restart Checkpoint, Settings, Main Menu. Confirm before losing unsaved progress.

## Settings
- Graphics presets
- Frame-rate preference where supported
- Camera and aim sensitivity
- Joystick size/opacity
- Button layout
- Subtitle size/background
- Music, effects and dialogue volume
- Accessibility options

## Cinematic transitions
Fade or simplify the gameplay HUD during authored cinematics. Restore it only when player control returns.

## UX acceptance tests
1. First-time player can identify movement and interaction controls without external instructions.
2. Objective text remains readable on a small phone screen.
3. Controls do not overlap across supported aspect ratios.
4. Cooldowns and unavailable actions are visually unambiguous.
5. Dialogue can be read without covering the speaker's face.
6. Pause/resume does not reset mission progress.
