# 🌈 Nintendo 3DS: game experience and platform opportunities

**Status:** design proposal only. StreetChavesRust consumes RustMultiConsoleFoundation; it does not implement a second 3DS backend.  
**Date:** 2026-11-28

## 🌈 1. Purpose

The 3DS is a game-experience target, not a second platform implementation inside StreetChavesRust.

The dependency direction remains:

```text
StreetChavesRust game logic and presentation requests
                    |
                    v
          RustMultiConsoleFoundation
                    |
                    v
       Nintendo 3DS platform backend
```

Foundation owns the 3DS toolchain, hardware bindings, displays, input, audio, storage, capabilities and packaging. StreetChavesRust owns the fighting-game experience: which information appears on each screen, what the touchscreen does, how optional 3DS features affect presentation, and what fallbacks exist on other platforms.

Do not add `ctru-rs`, `ctru-sys`, `libctru`, citro3d, citro2d, NDSP, devkitPro or framebuffer management directly to the game crate. Those belong to Foundation's backend. StreetChavesRust should consume only Foundation's neutral runtime/capability contracts.

## 🌈 2. Design principles

1. **The fight remains the focus.** The upper screen is the primary match view; secondary-screen features must never hide essential combat feedback.
2. **The lower screen adds information or convenience.** It should not become a mandatory second controller during a fast fight.
3. **Touch is optional.** Every essential command remains usable with the physical controls.
4. **One game, multiple layouts.** Desktop, web and single-screen platforms retain a complete usable experience.
5. **No platform leakage.** Game code asks for display capabilities and submits display-tagged presentation output; it does not know about libctru screen enums or raw framebuffers.
6. **Optional hardware features are enhancements.** 3D, motion, camera, microphone and model-specific controls may be disabled or unavailable without breaking the match.
7. **Keep simulation deterministic.** Touch, gyro, camera, wireless and presentation effects must not silently alter the source-compatible combat tick.

## 🌈 3. Dual-screen design inspirations

These games are references for interaction patterns, not templates to copy.

| Game | Observed design pattern | Lesson for StreetChavesRust |
|---|---|---|
| [Castlevania: Dawn of Sorrow](https://strategywiki.org/wiki/Castlevania:_Dawn_of_Sorrow/Controls) | Main action on one display; the other can show a map or switchable status/enemy information. | Keep useful fighter and opponent information visible without pausing or opening a menu. |
| [Mario Kart DS](https://csassets.nintendo.com/noaext/image/private/t_KA_PDF_MIN/DS_Mario_Kart_DS?_a=DATAg1AAZAA0) | Race view on the upper screen and course map on the lower screen; the map display can be changed. | Use the lower display for persistent, glanceable match context rather than duplicating the main fight. |
| [The World Ends With You](https://www.gamespot.com/reviews/the-world-ends-with-you-review/1900-6189661/) | Both displays participate in simultaneous combat, with different characters and input methods. | A bold reference for a special dual-screen mode, but not the default: simultaneous independent fighter control could overload a one-on-one fighting game. |

### 🌈 3.1 Recommended Street Chaves layout

**Upper screen — the fight**

- Main 1v1 action, stage, fighters and essential combat HUD.
- Health, round timer, round result and super/energy indication remain legible here.
- The 3DS top display is 400 × 240. The existing game has a 400 × 300 logical compatibility viewport, so the port must validate a deliberate composition change instead of blindly cropping or distorting the image.
- Use a 3DS-specific layout profile if needed; do not change simulation coordinates to solve a presentation constraint.

**Lower screen — the fighter's corner**

Recommended default content:

- Player and opponent portraits, names and selected fighter details.
- Move list / command reference for the selected fighter.
- Recent input history or command-recognition feedback.
- Combo and round statistics, with no essential information available only here.
- A context panel that can switch between **Commands**, **Match data**, and **Training** using touch or physical buttons.

The lower display is 320 × 240 and should be treated as its own coordinate space. Avoid shrinking the entire upper-screen image and duplicating it below.

### 🌈 3.2 Touchscreen interactions

Good candidates:
- Switch the lower panel between commands, match data and training telemetry.
- Browse a move list and reveal command notation, timing hints or source notes.
- Select a replay segment or training drill.
- Navigate character/stage selection and options.
- Toggle nonessential overlays such as hitbox visualization in a developer/training build.

Avoid:
- Making a touch gesture the only way to block, jump, attack or execute a special move.
- Requiring rapid stylus tapping during competitive combat.
- Placing controls near screen edges where the hand or stylus obscures important information.
- Letting touchscreen events bypass the existing logical-input and deterministic-tick pipeline.

## 🌈 4. Nintendo 3DS capabilities StreetChaves could exploit

The following are optional experience ideas. Their implementation depends on capabilities actually exposed by Foundation and on the user's hardware model.

### 🌈 4.1 Autostereoscopic 3D on the upper display

Potential uses:
- Separate the stage background, fighters, foreground effects and HUD into subtle depth planes.
- Add depth to hit sparks, projectiles and special-move presentation.
- Give character-select and victory sequences a more theatrical composition.

Constraints:
- The screen provides 400 × 240 pixels per eye for 3D presentation; it is not an 800-pixel-wide gameplay canvas.
- Keep a clean 2D mode and a user-controlled depth setting.
- Never make depth essential for judging hitboxes, distance or attack timing.
- Keep UI text and critical combat indicators comfortably readable.
- 2DS models do not provide stereoscopic display; the game must work in 2D.

### 🌈 4.2 Accelerometer and gyroscope

Possible optional uses:
- Tilt to rotate a fighter portrait/model or inspect a stage in character selection.
- A gentle tilt interaction in a bonus presentation, training toy or gallery.
- Motion-based navigation of a noncompetitive menu, with a sensitivity/calibration option.

Do not use raw device tilt for frame-critical attacks, blocking or movement in the standard fighting mode. It risks inconsistent inputs, accessibility problems and accidental commands.

### 🌈 4.3 Cameras and augmented reality

Possible optional uses:
- An AR photo/poster mode that places a fighter-themed frame or title card over a camera image.
- A victory-card/photo booth mode.
- A camera-based gallery feature that remains completely separate from the match and normal saves.

Constraints:
- Camera support is optional and permissions/availability must be handled explicitly.
- Never require a camera to play.
- Do not upload, share or persist captured images without a clear user action.
- Avoid claiming that a camera image is a usable 3D stage asset without a separate, justified implementation.

### 🌈 4.4 Microphone

Possible optional uses:
- A voice-reactive easter egg in a bonus screen.
- A training/tutorial experiment that detects a simple loudness threshold.

Do not make voice recognition a required command system or a competitive input. Ambient noise and hardware variation make it unsuitable as a core fighting control.

### 🌈 4.5 StreetPass and local wireless

**StreetPass remains a local communication feature.** It can inspire an asynchronous exchange of small, validated game records, subject to a real homebrew implementation and Foundation support.

Potential data:
- A compact ghost/challenge record with a versioned schema.
- A deterministic replay seed plus logical inputs, if the replay format is safe and sufficiently small.
- A selected fighter, stage ID, time/score and a user-authored challenge label.
- A local challenge card that the recipient can inspect and optionally play.

Security and compatibility:
- Treat received data as untrusted input.
- Validate schema, lengths, fighter/stage IDs, replay version and resource references.
- Never execute received code or load arbitrary native add-ons.
- Do not include account details, precise location, contact data or other personal information.
- Keep the exchange opt-in and provide a clear disable/reset control.
- Treat homebrew StreetPass service access as an exploratory feasibility task, not an assumed Foundation capability.

Direct local wireless multiplayer could be a separate later experiment. It is not required for the first 3DS port.

**Do not plan around SpotPass or official online game services.** Nintendo ended online play and other internet-dependent functionality for 3DS software on 2024-04-08. Nintendo states that StreetPass local communication remains available while SpotPass features that require online communication no longer do.

References:
- [Nintendo: discontinuation of 3DS online services (Portuguese)](https://pt-americas-support.nintendo.com/app/answers/detail/a_id/63230/p/605/c/950)
- [Nintendo: StreetPass feature overview](https://en-americas-support.nintendo.com/app/answers/detail/a_id/404/p/50/c/950)
- [Nintendo: local wireless vs internet](https://en-americas-support.nintendo.com/app/answers/detail/a_id/701)

### 🌈 4.6 New Nintendo 3DS-specific controls and NFC

New Nintendo 3DS models add controls such as the C-Stick and ZL/ZR buttons; NFC availability also depends on model/accessory. These should be optional remapping inputs, not required controls.

Possible use:
- Extra remappable shortcuts for training overlays, replay navigation or camera/menu control.
- Optional amiibo/NFC experiments only if a Foundation capability is implemented and a legally safe data design is defined.

Do not confuse the New 3DS feature set with the baseline capabilities of every 3DS-family device.

## 🌈 5. Feature priority

| Priority | Feature | Reason |
|---|---|---|
| P0 | Independent upper/lower layouts | The defining 3DS experience and the first design validation |
| P0 | Touchscreen panel navigation | Low-risk utility with physical-control fallback |
| P1 | Move list, command history and training telemetry | Directly useful to a fighting game |
| P1 | Optional stereoscopic depth | Distinctive 3DS presentation without changing simulation |
| P2 | Accelerometer/gyro in menus or gallery | Optional novelty; avoid competitive input |
| P2 | Camera/AR poster or photo mode | Interesting self-contained bonus mode |
| P3 | StreetPass ghost/challenge exchange | Strong portable-game idea, but needs a feasibility/security prototype |
| P3 | Local wireless versus/training exchange | Separate multiplayer networking project |
| P3 | Microphone easter egg | Optional novelty, not gameplay-critical |
| P3 | NFC/amiibo interaction | Model/accessory-dependent and outside the baseline port |

## 🌈 6. Compatibility and fallback behavior

- On a single-display host, the game remains fully playable and the lower-screen panel becomes an ordinary pause/menu/help overlay.
- On 2DS, render the upper screen in 2D with no lost gameplay content.
- On original 3DS models, do not expose New 3DS-only buttons or performance assumptions.
- On New 3DS, discover optional C-Stick/ZL/ZR/NFC capabilities instead of assuming them from the generic 3DS target.
- When touch is unavailable, every lower-screen navigation action remains reachable through physical controls.
- When gyro, camera, microphone or local wireless is unavailable, hide or disable only the associated optional feature.

## 🌈 7. Implementation sequence and acceptance criteria

1. **Experience mockup:** define upper-screen fight composition and at least three lower-screen panel states using placeholder assets.
2. **Foundation capability integration:** query display count, resolution, touch, stereo, motion and optional hardware capabilities through Foundation's neutral API. No direct 3DS FFI in StreetChavesRust.
3. **Dual-screen slice:** show distinct content on both screens and navigate the lower panel using both touch and buttons.
4. **Game integration:** connect move data, command history and training telemetry without changing deterministic combat behavior.
5. **Optional 3DS effects:** prototype stereo depth and menu motion separately; keep a complete 2D/physical-input path.
6. **Exploratory features:** evaluate camera/AR and local challenge exchange only after the basic port is stable.

The experience can be considered validated when:
- the upper screen retains a complete readable match view;
- the lower screen presents useful, distinct and navigable information;
- no essential combat action requires touch or motion;
- a single-screen/2D fallback retains full gameplay;
- optional hardware features are capability-gated and can be disabled;
- deterministic replay/state tests match the existing non-3DS game core.

## 🌈 8. Sources and inspiration

- [Castlevania: Dawn of Sorrow — screen and control reference](https://strategywiki.org/wiki/Castlevania:_Dawn_of_Sorrow/Controls)
- [Mario Kart DS — official manual](https://csassets.nintendo.com/noaext/image/private/t_KA_PDF_MIN/DS_Mario_Kart_DS?_a=DATAg1AAZAA0)
- [The World Ends With You — GameSpot review](https://www.gamespot.com/reviews/the-world-ends-with-you-review/1900-6189661/)
- [Nintendo 3DS hardware overview](https://www.nintendo.com/en-gb/Hardware/Nintendo-History/Nintendo-3DS/Nintendo-3DS-636017.html)
- [Nintendo 3DS family feature comparison](https://www.nintendo.com/eu/media/downloads/systems_7/nintendo_3ds_24/3DS_Family_PDF_table_enGB.pdf)
- [Nintendo: StreetPass feature overview](https://en-americas-support.nintendo.com/app/answers/detail/a_id/404/p/50/c/950)
- [Nintendo: discontinuation of online services](https://pt-americas-support.nintendo.com/app/answers/detail/a_id/63230/p/605/c/950)
