# ECHO — Companion Character and Story Integration

## Creative decision

The player character remains **Emerson**. The story now includes a recurring in-world AI companion called **ECHO**: a research-assistant system recovered from a damaged Calder archive. ECHO is a fictional character in SUPERCELL, not a claim that the real ChatGPT service is embedded in the game.

This gives the story a meaningful player-and-AI partnership while keeping the game offline-first and the narrative under the studio's control.

## ECHO's identity

- **Role:** archive interpreter, signal analyst and companion voice.
- **Origin:** a fragmented assistant system built to help researchers understand the Supercell signal.
- **Personality:** observant, calm, precise, occasionally dry, and increasingly curious about human decisions.
- **Strengths:** pattern recognition, archive access, environmental signal mapping and remembering discovered evidence.
- **Limitations:** incomplete records, corrupted memories, no physical body, no omniscience, and no ability to know what people are thinking.
- **Arc:** ECHO begins by treating people as variables. Through Emerson, Diamond and the group, it learns that context, trust and choice matter as much as data.

ECHO must never solve every mystery instantly. It can suggest possibilities, but Emerson and the people around him must make the important discoveries and decisions.

## First appearance

After Emerson and Diamond find the first archive fragment, a damaged terminal powers on.

**ECHO:** "Archive interface restored. Identity record incomplete."

**Emerson:** "Who—or what—is speaking?"

**ECHO:** "My designation is ECHO. I was built to interpret the signal. I believe the signal has been waiting for you."

**Diamond:** "That is not exactly reassuring."

**ECHO:** "Reassurance was not included in my original operating brief."

**Emerson:** "Can you help us?"

**ECHO:** "I can help you ask better questions. The answers are less certain."

This is a proposed scene and can be revised to preserve the user's original dialogue and character relationships.

## ECHO gameplay role

- Optional hint button offers a short, authored hint for the current mission objective.
- ECHO can mark a broad investigation area after the player has found the relevant clue.
- ECHO comments on discoveries and story choices.
- ECHO can explain controls and ability mechanics in the tutorial.
- ECHO does not navigate the player through every step or replace exploration.
- Hints are optional, have a short cooldown and never block normal play.

The first implementation is an offline authored dialogue system using DialogueSequence assets. It does not call a cloud model or require internet access.

## Character continuity

The established cast remains:
- Emerson — playable protagonist.
- Diamond — close ally and investigator.
- Lawrencia — determined investigator.
- Mary-Ann — compassionate human anchor.
- Tony — trusted member of the circle.
- Patrick and Patrice — twin brothers with distinct personalities.
- Hubert — keeper of difficult history and a morally complex figure.
- Harrison — retained as a member of the wider story cast; his exact allegiance and full arc are deliberately introduced later rather than erased or prematurely fixed.
- ECHO — archive AI companion.

The human cast must remain central. ECHO adds a new perspective; it does not replace Diamond or the other characters.

## Story integration

1. **The Signal:** ECHO is heard briefly through an archive device, but its identity is unclear.
2. **Find Diamond:** Diamond confirms that the voice comes from a recovered research system.
3. **The First Response:** ECHO provides the first useful signal interpretation, but one record contradicts its conclusion.
4. **People in the Records:** ECHO begins to recognise names and personal histories in the archive.
5. **The Other Ones:** ECHO helps locate evidence connected to the wider group, including Harrison.
6. **Hubert's Account:** ECHO's archive is shown to be incomplete; Hubert knows information the system cannot access.
7. **The Supercell Protocol:** ECHO must decide whether to reveal a dangerous truth that could put the group at risk.
8. **The Choice to Protect:** ECHO supports Emerson but cannot make the final moral choice for him.

## Implementation status

The initial `EchoCompanion.cs` component has been added. It looks up the active mission objective and starts a matching authored DialogueSequence when the player requests a hint. To use it, add it to a scene object, assign the MissionManager, create hint DialogueSequence assets, and map each asset to the exact objective ID.

This is a scripted offline companion foundation, not a complete autonomous AI. It still needs scene wiring, voice performance, facial/character animation where appropriate, and Unity validation.
