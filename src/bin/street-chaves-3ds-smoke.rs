//! StreetChavesRust playable Foundation consumer for Nintendo 3DS.
//!
//! The game loop uses the repository's actual fixed-step FightSimulation and
//! FightPresentationHost. It contains no direct ctru/libctru or framebuffer API.

#[cfg(target_os = "horizon")]
fn main() -> Result<(), Box<dyn std::error::Error>> {
    use std::path::Path;

    use foundation_platform_3ds::{RuntimeConfig, ThreeDsHost};
    use street_chaves::input::Button;
    use street_chaves::native_foundation::FightPresentationHost;

    // A user SD-card folder overrides the bundled, read-only assets for modding.
    const SD_GAME_ROOT: &str = "sdmc:/3ds/StreetChaves/game";
    const ROMFS_GAME_ROOT: &str = "romfs:/game";

    let host = ThreeDsHost::new()?;
    let mut presentation = FightPresentationHost::with_host(
        host,
        RuntimeConfig {
            title: "Street Chaves Rust - Nintendo 3DS".into(),
            width: 400,
            height: 240,
            pixel_art: true,
        },
    )?;

    let mut fight = build_fight();
    fight.configure_cpu_opponent(true, 4);
    fight.set_cpu_campaign_phase(1);

    let sd_game_root = Path::new(SD_GAME_ROOT);
    let romfs_game_root = Path::new(ROMFS_GAME_ROOT);
    let game_root = if sd_game_root.join("Dados/Recursos.ini").is_file() {
        Some((sd_game_root, "SD-card override"))
    } else if romfs_game_root.join("Dados/Recursos.ini").is_file() {
        Some((romfs_game_root, "bundled RomFS"))
    } else {
        None
    };

    if let Some((game_root, source)) = game_root {
        eprintln!(
            "Loading original Street Chaves resources from {source}: {}",
            game_root.display()
        );
        let messages = presentation.load_original_game(game_root, 1, [1, 4], &mut fight, true);
        // Keep startup diagnostics available to a debugger without opening a
        // second console that would steal one of the LCD framebuffers.
        for message in messages {
            eprintln!("{message}");
        }
    } else {
        if let Some(error) = presentation.host().romfs_initialization_error() {
            eprintln!("RomFS mount unavailable: {error}");
        }
        eprintln!(
            "Original game data was not found in RomFS or at {SD_GAME_ROOT}; using the built-in training stage and vector fighters."
        );
    }

    // The upper screen is the fight. The lower screen is a small command/status
    // panel. L/R play Quico's user-supplied victory voice variants when available.
    while presentation.host().main_loop() {
        let (_batch, samples) = presentation.poll_input_ticks()?;

        for inputs in samples {
            if inputs[0].was_pressed(Button(4)) {
                let _ = presentation.play_quico_voice_preview(1);
            }
            if inputs[0].was_pressed(Button(5)) {
                let _ = presentation.play_quico_voice_preview(2);
            }

            presentation.tick_fight(&mut fight, inputs);
            presentation.update_camera(&mut fight);
        }

        presentation.render_fight_multi_display(&fight, &[])?;
        presentation.host().wait_for_vblank();

        if presentation.should_quit() {
            break;
        }
    }

    Ok(())
}

#[cfg(target_os = "horizon")]
fn build_fight() -> street_chaves::fight_simulation::FightSimulation {
    use street_chaves::chaves_specials::ChavesSpecialContext;
    use street_chaves::combat_runtime::{
        BodyBox, CombatState, FighterState, VictoryAnimationContext, ACTION_IDLE, FORCE_WEAK,
        SIDE_LEFT, SIDE_RIGHT,
    };
    use street_chaves::fight_simulation::{FightSimulation, FightSimulationConfig};

    let fighter = |character_id: u8, facing: u8, x: f64| FighterState {
        sprite_frame: 0,
        character_id,
        action_id: ACTION_IDLE,
        action_frame: 0,
        action_duration: 30,
        facing,
        force_strength: FORCE_WEAK,
        defending: false,
        invulnerable: false,
        hit_count: 0,
        hit_timer: 0,
        attack_damage: 0,
        angular_velocity: 0,
        attack_active: false,
        walking_forward: false,
        attack_box: None,
        is_kick: false,
        recoil: 0,
        hitstun: 0,
        rotation_step: 0,
        vertical_velocity: 0,
        in_air: false,
        x,
        y: 240.0,
        speed: 8.0,
        distance_ai: 120,
        health: 125.0,
        power: 100,
        charge_power: 0.0,
        jump_direction: 0,
        low_time: 0,
        back_time: 0,
        sequence_state: 0,
        sequence_timer: 0,
        punch_charge: 0,
        kick_charge: 0,
        body: BodyBox {
            x1: -18.0,
            y1: 30.0,
            x2: 13.0,
            y2: 170.0,
        },
    };

    let state = CombatState {
        tick_index: 0,
        game_state: 7,
        camera_x: 0.0,
        clock_stopped: false,
        fighters: [fighter(1, SIDE_RIGHT, 132.0), fighter(4, SIDE_LEFT, 268.0)],
        effects: Default::default(),
        pending_sound: None,
        screen_flash: 0,
        screen_shake: 0,
    };

    FightSimulation::new(
        state,
        FightSimulationConfig {
            special: ChavesSpecialContext {
                charge_gain: 1.0,
                charge_max: 100.0,
                ground_y: 240.0,
            },
            frame: VictoryAnimationContext {
                sprite_offset: 0,
                ground_y: 240.0,
                camera_x: 0.0,
                camera_left_limit: 0.0,
                camera_right_limit: 400.0,
            },
            effect_camera_y: 0.0,
        },
        2026,
    )
}

#[cfg(not(target_os = "horizon"))]
fn main() {
    eprintln!("This StreetChavesRust executable targets armv6k-nintendo-3ds via Foundation.");
}
