# SUPERCELL Art and Animation Asset Pipeline

## Visual target

SUPERCELL should feel like a premium, character-led third-person adventure made for Android. Its identity is grounded near-future African urban science fiction: recognisable streets, lived-in homes, community spaces, believable research facilities and a mysterious signal. Avoid generic neon-city overload.

## Asset priority for the first vertical slice

### 1. Emerson — player character
- Original, recognisable silhouette and readable clothing layers.
- Neutral, walk, run, turn, stop, jump and landing animations.
- Dialogue idle, listening, speaking and reaction poses.
- Ability anticipation, pulse release and recovery animations.
- Consistent face, hair, clothing and proportions across all shots.

### 2. Diamond — first major supporting character
- Distinct silhouette and colour identity.
- Idle, approach, turn, conversational gestures and concerned reaction.
- Two-shot and over-the-shoulder dialogue framing.
- Facial expression changes tied to dialogue beats.

### 3. ECHO presentation
- Initially represented through a small archive-device UI, waveform and a restrained cyan signal motif.
- Do not give ECHO a humanoid robot body in the first slice; preserve its mysterious voice-first identity.
- Use a clean speaker label and optional waveform animation during voice playback.

### 4. Calder environment
- One compact neighbourhood block with a home/apartment exterior, street corner, small shops, a community space and a research access point.
- Modular building facades, doors, windows, signs, pavement, street furniture and practical lights.
- A skyline backdrop to imply a larger city without requiring a large open world.
- Environmental storytelling through posters, old equipment, local notices and small details.

### 5. Effects
- Supercell pulse: brief anticipation, bright compact core, controlled ring or distortion, few particles and quick fade.
- Signal clue: subtle shimmer, directional hint and short audio cue.
- Keep effects readable against both bright and dark scenes.

## Animation state requirements

The first character controller should eventually use a parameter-driven Animator:
- MoveSpeed (float)
- IsGrounded (bool)
- IsSprinting (bool)
- Jump (trigger)
- Interact (trigger)
- Pulse (trigger)
- DialogueState (integer)

Transitions must avoid snapping between locomotion and dialogue. Use blend trees for idle/walk/run where available. Keep root motion disabled initially unless it is deliberately tested against the CharacterController.

## Mobile asset budgets

- Use LODs for environment props and characters where they materially reduce rendering cost.
- Bake static environment lighting where possible.
- Share materials and texture atlases across repeated props.
- Keep transparent VFX layers limited to reduce overdraw.
- Use compressed mobile texture formats and sensible texture sizes.
- Use occlusion culling only after profiling confirms a benefit.
- Profile the lowest supported Android device rather than relying on Editor performance.

## Art acceptance checks

- Character silhouette remains readable on a phone screen.
- Dialogue framing keeps faces and subtitles clear.
- Important interaction objects are visually distinct.
- Pulse effects do not obscure the environment or objective markers.
- No copyrighted characters, logos, music or unlicensed marketplace assets.
- Check all scenes in landscape and across multiple aspect ratios.

## Production truth

The repository currently contains design direction and gameplay code foundations. Actual 3D models, rigged characters, animation clips, environment art, audio, Unity scenes and Android builds must still be created/imported and tested. Concept art is not a playable asset.
