# Secret menus, galleries, skins, and unlockable content

## Status and scope

**Status:** documentary proposal; not an implementation claim.

This document captures the menu easter eggs, inspection galleries, cheat access, cosmetic variants, unlockable stages and bonus fighters proposed for StreetChavesRust. It guides later source inspection, design, implementation and validation.

The Pascal/SDL2 game is the normative behavioral reference for the original PC game. The independent C/SDL3 port is comparative evidence. Neither should be assumed to contain the proposed secret-menu or unlock progression until the relevant code and runtime behavior have been inspected. This document does not assert that the current game already has a main menu, cheat menu, unlock save format or any proposed skins.

The inspiration is the hidden Music Test and Cheat Mode sequence in Donkey Kong Country 2. StreetChavesRust should adopt the spirit of discovering secrets through input, not copy its presentation or assume identical implementation details.

## Product goals

- Make hidden content discoverable through deliberate controller/keyboard sequences.
- Provide read-only ways to inspect music, stages, fighters and skins without starting a match.
- Keep cheats separate from normal progression and make their effects explicit.
- Add cosmetic variety without changing fighter identity or combat balance.
- Make selected characters, stages and cosmetics unlockable through documented progression.
- Keep the design platform-neutral for native SDL3, browser/WASM and future console targets.

## Main-menu secret inputs

### Music & Gallery: five consecutive Down presses

From the main menu, pressing **Down five times consecutively** opens the hidden **Music & Gallery** screen.

This is a proposed interaction. First inspect the current screen flow and input sampler to determine whether a main menu already exists and where the sequence can be attached. If no suitable main menu exists yet, document the intended insertion point in the screen-flow specification rather than inventing a parallel menu.

The sequence recognizer should:

- Consume logical menu-navigation actions, not hard-coded keyboard scancodes.
- Count five distinct Down press edges; holding Down must not count as five presses.
- Reset its count when a different logical action, confirmation, cancellation, focus loss or configurable timeout interrupts the sequence.
- Avoid moving the ordinary menu selection five times as an unintended side effect. Define whether the sequence is intercepted in a neutral/secret-input state or ordinary navigation is suppressed during recognition.
- Work consistently with keyboard and gamepad mappings.
- Give subtle feedback only after successful activation; do not advertise the sequence in the normal menu.

### Cheat Menu: Konami Code

**Decision: cheats are no longer opened by pressing Down ten times.** The old proposed Down × 10 shortcut is superseded and must not be implemented as the cheat-menu trigger.

The hidden **Cheat Menu** is opened with the classic Konami Code sequence:

**Up, Up, Down, Down, Left, Right, Left, Right, B, A**

The sequence is entered from the main menu using logical directional and button actions. Start is not required in the initial specification. Do not add an optional Start suffix unless source/UX validation later establishes a reason.

Recognition requirements:

- Match the exact ordered sequence, with distinct press edges for each action.
- Use the game's logical input abstraction so keyboard and gamepad layouts both work.
- Reset safely on a wrong action, focus loss, menu transition or timeout.
- Do not interpret held buttons as repeated sequence entries.
- Avoid triggering ordinary menu actions while a candidate secret sequence is being entered; define and test the interception policy.
- Keep the Konami Code as the sole secret-menu entry for cheats. The five-Down Music & Gallery sequence remains independent.
- Do not silently enable cheats merely by entering the menu. The player must explicitly select and activate each cheat.

The two secrets are independent: five Down presses open Music & Gallery; the Konami Code opens Cheat Menu. There is no ten-Down cheat shortcut.

## Music & Gallery

The gallery is an inspection experience, not a match setup screen.

### Music Player

- List available music tracks with stable IDs and human-readable names.
- Play, pause, stop and navigate tracks.
- Show the current track name while playing.
- Where supported by source data, expose stage/theme associations and provenance.
- Clearly distinguish implemented tracks from placeholders or unavailable assets.
- Follow the repository's asset provenance and licensing policy; do not assume every source-port track is cleared for redistribution.

### Stage Viewer

- Browse available stages without entering combat.
- Preview the stage background and available layers/animations.
- Show stage name and unlock state.
- Keep preview rendering read-only: no fighter simulation, collision, timer or match state should run.
- Locked stages may show a silhouette or short description, but must not reveal unavailable assets.

### Fighter Viewer

- Browse playable and bonus fighters.
- Preview available idle, movement, attack and victory animations when assets/data exist.
- Show fighter name and whether the entry is base roster, optional extension or locked bonus content.
- Keep inspection separate from combat runtime; do not instantiate a live fight just to display a character.

### Skin Gallery

- Browse each fighter's cosmetic variants.
- Preview available sprites, animation mappings, portrait/icon and palette.
- Clearly label locked skins and their unlock requirements.
- A gallery preview must not change the selected fighter's saved/default skin.

## Skins and cosmetic variants

A skin is a presentation variant of an existing fighter. By default it does not create a new fighter identity, alter combat attributes, change commands or affect hitboxes.

Initial concepts from the design discussion:

| Base fighter | Proposed skin | Notes |
|---|---|---|
| Chaves | Seu Madruga outfit | Cross-character costume concept; Chaves remains the selected fighter |
| Seu Madruga | Chaves outfit | Reciprocal cross-character costume concept |
| Chaves | Acapulco | Episode/theme-inspired beach look |
| Seu Madruga | Acapulco | Episode/theme-inspired beach look |
| Quico | Acapulco | Episode/theme-inspired beach look |
| Chiquinha | Acapulco | Episode/theme-inspired beach look |
| Senhor Barriga | Acapulco | Episode/theme-inspired beach look |

These are creative targets, not claims that assets already exist or may be redistributed. Each skin needs a verified asset/source path or must be marked as requiring new original artwork.

### Skin data contract

The eventual content model should describe a skin declaratively and reference, rather than duplicate, the base fighter's gameplay definition. Candidate fields:

- Stable skin ID and display name.
- Base fighter ID.
- Sprite/spritesheet resource references.
- Animation/frame mapping overrides, where necessary.
- Portrait and select-screen presentation.
- Palette/material overrides, where applicable.
- Optional preview metadata.
- Unlock requirement and provenance/license metadata.

Missing skin-specific animation frames need a defined fallback or explicit unavailable state, never an accidental out-of-bounds asset lookup. A skin may override presentation assets only; gameplay overrides require a separate, explicit fighter-variant design and compatibility review.

## Unlockable stages and Acapulco content

Acapulco is the first proposed themed content set.

Candidate content:
- One or more Acapulco stage entries, such as a beach and a hotel/pool setting, only where source evidence or newly created assets support them.
- Acapulco-themed skins for selected fighters.
- Related music entries when a valid track and usage rights are established.
- Optional stage intro/presentation details, if the original game flow supports them.

The Acapulco stage is intended to be unlockable rather than automatically available from the beginning. The exact unlock condition remains open pending progression design and confirmation of the available campaign/match flow.

A stage unlock should register the stage in the same content/unlock system used by other bonus content. It must not require a one-off hard-coded menu exception.

## Bonus fighters: Chapolin villains

The proposed bonus roster may include villains from Chapolin Colorado. Initial research candidates:

- Tripaseca
- Quase Nada
- Racha Cuca
- Alma Negra

These names are a candidate list for research, not a confirmed roster or assertion that usable game assets exist. For each candidate, investigate source references, asset availability, provenance and licensing, animation completeness, and feasibility of implementing a complete fighter.

A bonus fighter is distinct from a skin. It needs its own fighter identity and validated gameplay data: commands, states, animations, frame events, hitboxes/hurtboxes, effects, sound references, AI behavior and selection metadata. A gallery-only entry may be used during research, but must not be represented as a playable unlock until required runtime data exists.

Keep the base 15-fighter roster boundary intact. Chapolin-related characters are optional bonus/extension content and must not silently alter the base roster or its compatibility IDs.

## Cheat system

Before adding a new cheat implementation, inspect the Pascal reference and current Rust code for existing cheat codes, debug switches, hidden menu actions or unlock bypasses. Reuse compatible existing behavior where possible; do not create duplicate cheat registries or claim an existing cheat system without source evidence.

The Cheat Menu should:
- List cheats with clear names and concise effect descriptions.
- Distinguish disabled/enabled state.
- Require explicit activation/deactivation.
- Indicate when a cheat affects progression or save integrity.
- Support a safe reset to defaults.
- Keep cheat activation separate from permanent unlock ownership.
- Avoid silently writing unlocks to a normal progression save when a cheat merely bypasses a requirement for the current session.

Potential cheat categories, subject to compatibility and balance review:
- Infinite lives or equivalent arcade continuation assistance, if the game has that concept.
- Unlock-all for local experimentation.
- Stage/fighter/skin access overrides.
- Match modifiers such as altered speed, where deterministic timing and simulation assumptions remain valid.

Cheats must not mutate underlying source fighter data or the content registry. Prefer explicit runtime flags or a scoped cheat configuration. If cheats are enabled, mark the current session as modified so save/progression policy can make an informed decision.

## Unlock progression and persistence

The unlock system should be data-driven and independent from the secret input recognizer.

It should support:
- Unlockable fighters, stages, skins and gallery entries.
- Stable content IDs rather than menu indexes or display strings.
- Declarative requirements such as victories, completed challenges, discovered secrets or campaign milestones.
- A clear locked/unlocked state and human-readable explanation of each requirement.
- Idempotent unlock grants: repeating the same event must not corrupt or duplicate ownership.
- Versioned persistence with safe defaults for older or missing save data.
- Separation between earned unlocks and temporary cheat overrides.
- Deterministic tests for unlock conditions and save/load migration.

Initial example ideas, not final balance decisions:
- Complete a defined number of fights to unlock an Acapulco skin.
- Win with a particular fighter to reveal a character-specific gallery entry.
- Complete a challenge set to unlock a bonus fighter.
- Discover a secret input to record a secret-discovery achievement.

Do not choose exact thresholds until campaign, match flow and save/config format have been inspected. Avoid making progression depend on online services.

## Suggested architecture boundaries

Keep the design platform-neutral and integrate it with existing game-flow/input/save abstractions rather than creating a second application framework.

Candidate responsibilities:

| Module/boundary | Responsibility |
|---|---|
| secret_input | Time-bounded sequences of logical input edges; generic recognizer with named sequences |
| secret_menu | Main-menu routing to hidden destinations |
| music_gallery | Track listing and playback controls |
| stage_gallery | Read-only stage previews |
| fighter_gallery | Read-only fighter/animation previews |
| skin_gallery | Skin browsing and previews |
| skin_system | Resolve cosmetic presentation overrides against a base fighter |
| cheat_system | Cheat definitions, activation state and scoped runtime effects |
| unlock_system | Requirements, unlock events and ownership state |
| content_registry | Stable IDs and metadata for fighters, stages, skins and tracks |

These are conceptual responsibilities, not a requirement to create one Rust crate or file per row. Choose concrete module boundaries after inspecting the current workspace and avoiding duplication with existing systems.

### Integration rules

- Secret sequences consume logical actions from the shared input layer.
- Screen routing remains separate from fight simulation.
- Galleries use existing asset/resource abstractions and do not assume direct filesystem access on WASM.
- Audio playback delegates to the existing audio host/Foundation integration.
- Unlock persistence belongs with the established save/config boundary.
- Skins resolve presentation resources without changing fighter gameplay data.
- Bonus fighters use the same validated fighter-data/runtime pipeline as the base roster.
- Cheats modify explicit runtime configuration, not source data or permanent unlock records.

## Phased implementation and validation plan

### Phase A — Source and workspace audit

- [ ] Inspect the actual main-menu/screen-flow implementation in Pascal, C and Rust.
- [ ] Search all references for cheat codes, debug flags, hidden inputs and existing unlock behavior.
- [ ] Inspect the logical input sampler and key/gamepad mapping.
- [ ] Inspect audio track/resource registration and playback APIs.
- [ ] Inspect stage/fighter asset loaders and preview-capable rendering paths.
- [ ] Inspect save/config schema and migration policy.
- [ ] Record source commits, file/symbol references and evidence confidence in the research register.

**Exit:** the proposal is reconciled with existing code; reuse points and true gaps are identified.

### Phase B — Secret input contract

- [ ] Specify edge-triggered sequence recognition, timeout, cancellation and focus-loss behavior.
- [ ] Add deterministic unit tests for five-Down Music & Gallery entry.
- [ ] Add deterministic unit tests for the Konami Code Cheat Menu entry.
- [ ] Test wrong-key reset, held-key behavior, simultaneous input, timeout and keyboard/gamepad logical mappings.
- [ ] Verify the ten-Down cheat shortcut is absent.
- [ ] Verify secret entry does not accidentally move the menu or activate normal menu commands.

**Exit:** the two independent secret sequences are deterministic and cannot be confused with ordinary navigation.

### Phase C — Gallery foundations

- [ ] Implement Music & Gallery routing.
- [ ] Add track listing and playback using the existing audio boundary.
- [ ] Add read-only stage preview.
- [ ] Add fighter and animation preview.
- [ ] Add skin gallery with locked/available states.
- [ ] Provide graceful behavior for missing or unavailable assets.

**Exit:** all four gallery areas can inspect registered content without starting or mutating a match.

### Phase D — Cheats

- [ ] Audit and reuse compatible existing cheat behavior.
- [ ] Implement the menu registry only for verified or explicitly new cheats.
- [ ] Add explicit activation, deactivation, descriptions and session-modified state.
- [ ] Test that cheat overrides do not mutate permanent unlock ownership or source fighter data.

**Exit:** cheats are accessible only through the Konami Code secret entry and have isolated, testable effects.

### Phase E — Skins and unlock progression

- [ ] Define stable skin IDs and base-fighter relationships.
- [ ] Implement presentation-only overrides and fallback validation.
- [ ] Add versioned unlock state and migration tests.
- [ ] Add the first verified skin as a vertical slice.
- [ ] Add Acapulco stage/content only after asset/source and rights review.
- [ ] Add unlock requirements after the match/campaign event model is understood.

**Exit:** at least one skin and one unlockable content item can be earned, persisted, browsed and selected without changing combat behavior.

### Phase F — Bonus fighter research and integration

- [ ] Research each candidate Chapolin villain independently.
- [ ] Record asset provenance and license status.
- [ ] Determine whether a complete, compatible fighter definition can be produced.
- [ ] Keep incomplete candidates gallery-only or clearly marked as unavailable.
- [ ] Integrate a candidate into the bonus roster only after runtime data and regression coverage are complete.

**Exit:** any promoted bonus fighter is a complete, selectable fighter and does not alter base-roster IDs or behavior.

## Test matrix

| Area | Required cases |
|---|---|
| Secret input | Exact sequence, wrong key, timeout, held input, focus loss, keyboard/gamepad mapping |
| Menu routing | Five Down opens gallery; Konami opens cheats; ten Down does not open cheats |
| Music | Track selection, playback, stop, missing track, host/backend failure |
| Stage viewer | Preview without simulation, locked stage, missing resource |
| Fighter viewer | Base and bonus entries, missing animation, no fight-state mutation |
| Skins | Correct base identity, sprite/frame fallback, portrait, locked state, no gameplay-data mutation |
| Cheats | Explicit toggle, session scope, unlock separation, reset |
| Unlocks | Requirement success/failure, repeated grant, save/load, old save migration |
| Bonus fighters | Stable IDs, roster separation, complete data validation, source/provenance audit |
| Platforms | Native host and browser/WASM resource/audio boundaries |

## Open decisions

- Does the current Rust branch already have a usable main menu, and which existing screen owns secret input?
- What cheat codes and debug actions already exist in the Pascal reference and Rust implementation?
- What timeout should secret sequences use? Choose it after testing real input repeat/latency behavior.
- Should Music & Gallery be available before any content is unlocked, with locked entries visible?
- Which exact Acapulco stages and music tracks are supported by verified source/assets?
- What progression events and save format are available for unlock requirements?
- Which Chapolin villains can be implemented with complete, properly sourced assets and fighter data?
- Should a cheat-enabled session be excluded from campaign progression, achievements or persistent rewards?

Until these questions are answered with source evidence or explicit product decisions, keep the relevant behavior marked as proposed rather than verified.
