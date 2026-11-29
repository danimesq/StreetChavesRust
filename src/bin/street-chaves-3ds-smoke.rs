//! StreetChavesRust consumer smoke test for Foundation's Nintendo 3DS backend.
//!
//! This file intentionally contains no ctru/libctru calls. All platform services
//! and framebuffer access are supplied by RustMultiConsoleFoundation.

#[cfg(target_os = "horizon")]
fn main() -> Result<(), Box<dyn std::error::Error>> {
    use foundation_platform_3ds::{
        DisplayFrameOutput, DrawCommand, MultiDisplayFrameOutput, Rect, Runtime,
        RuntimeConfig, ThreeDsHost, DISPLAY_BOTTOM, DISPLAY_TOP,
    };

    let host = ThreeDsHost::new()?;
    let mut runtime = Runtime::new(
        host,
        RuntimeConfig {
            title: "Street Chaves Rust - 3DS".into(),
            width: 400,
            height: 240,
            pixel_art: true,
        },
    )?;

    println!("StreetChavesRust / Foundation 3DS host initialized.");
    println!("Top display: 400x240. Touch display: 320x240.");
    println!("Press START to exit.");

    loop {
        if !runtime.host().main_loop() {
            break;
        }

        let frame = runtime.step_multi_display(|context| {
            let phase = ((context.frame_number / 16) % 2) as u8;
            MultiDisplayFrameOutput {
                displays: vec![
                    DisplayFrameOutput {
                        display: DISPLAY_TOP,
                        draw_commands: vec![
                            DrawCommand::Clear {
                                rgba: [16, 18, 34, 255],
                            },
                            // Arcade HUD, fighters and a pulse between them.
                            DrawCommand::Rect {
                                rect: Rect::new(18, 16, 364, 28),
                                rgba: [36, 48, 72, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(28, 22, 142, 14),
                                rgba: [214, 54, 64, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(230, 22, 142, 14),
                                rgba: [54, 112, 224, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(52, 92, 88, 108),
                                rgba: [236, 180, 72, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(260, 92, 88, 108),
                                rgba: [72, 190, 148, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(188, 118, 24, 24),
                                rgba: if phase == 0 {
                                    [255, 240, 120, 255]
                                } else {
                                    [255, 108, 80, 255]
                                },
                            },
                        ],
                    },
                    DisplayFrameOutput {
                        display: DISPLAY_BOTTOM,
                        draw_commands: vec![
                            DrawCommand::Clear {
                                rgba: [20, 30, 42, 255],
                            },
                            // A simple lower-screen "fighter corner" placeholder.
                            DrawCommand::Rect {
                                rect: Rect::new(12, 12, 296, 42),
                                rgba: [44, 68, 96, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(18, 68, 132, 62),
                                rgba: [64, 132, 204, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(170, 68, 132, 62),
                                rgba: [204, 92, 84, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(18, 146, 132, 76),
                                rgba: [76, 164, 124, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(170, 146, 132, 76),
                                rgba: [184, 144, 64, 255],
                            },
                            DrawCommand::Rect {
                                rect: Rect::new(
                                    context.input.pointer_x.clamp(0, 319),
                                    context.input.pointer_y.clamp(0, 239),
                                    7,
                                    7,
                                ),
                                rgba: [255, 255, 255, 255],
                            },
                        ],
                    },
                ],
                audio: Vec::new(),
            }
        })?;

        if frame.input.quit_requested {
            break;
        }
        runtime.host().wait_for_vblank();
    }

    Ok(())
}

#[cfg(not(target_os = "horizon"))]
fn main() {
    eprintln!(
        "This StreetChavesRust smoke binary targets armv6k-nintendo-3ds via Foundation."
    );
}
