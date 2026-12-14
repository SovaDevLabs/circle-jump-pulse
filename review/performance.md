# Pulse 0.0.1-alpha.1 on Ubuntu Touch

The game uses a 2D scene. Reducing the unused 3D shadow maps frees memory without changing the viewport. The camera now smooths motion only during play. The ring shader used the clock even though its animation speed was zero. Using the same constant values lets Godot stop redrawing the paused scene.

## ARM64 emulator measurements

| Scene | Alpha CPU | Alpha.1 CPU | Alpha PSS (MiB) | Alpha.1 PSS (MiB) |
| --- | ---: | ---: | ---: | ---: |
| Menu | 65.9% | 3.7% | 300.0 | 147.5 |
| First orbit | 69.0% | 67.4% | 306.9 | 149.9 |
| Paused | 99.2% | 3.7% | 307.0 | 150.9 |

These are medians of three consecutive four-second samples of the game process. CPU is expressed as a share of one core. Proportional set size (PSS) counts private pages and a share of shared pages. The [raw samples](samples.csv) list XWayland separately. Active play used about the same CPU in both builds.

The two Clicks ran in sequence on the same Ubuntu Touch 24.04-2.x ARM64 PDK emulator with two virtual CPUs, 2560 MiB of RAM, a 720 × 1280 display and software rendering. Both launched through Lomiri with sound and music off. The baseline was the published [0.0.1-alpha](https://github.com/SovaDevLabs/circle-jump-pulse/releases/tag/v0.0.1-alpha). The [updated code](https://github.com/SovaDevLabs/circle-jump-pulse/compare/v0.0.1-alpha...65ba617) kept Godot 3.6.2, GLES2, XWayland and the 60 FPS target. Ring placement varies between runs. This short comparison cannot predict frame times or battery life on a physical phone.

To repeat the measurement, let the menu settle, then run the following command inside the emulator. Repeat while orbiting the first ring without jumping, then again with the game paused. Use a shell with permission to read the process's memory statistics.

```sh
python3 review/measure.py "$(pgrep -u phablet -x circle-jump)"
```

## Input and rendering checks

The ARM64 package was installed and launched through Lomiri. A left click, Space and a virtual touchscreen press each launched the ship. The in-engine tests also exercise nonzero touch IDs, paired events, immediate jumps, pause and resume, focus loss, scoring, timeout, replay and saved scores.

On a Linux host with Xvfb and Mesa, use the graphical editor from the build. The first command runs the exported pack with temporary saves. The second compares that pack against a previous pack on the same renderer. Set `before` to the path of the original `circle_jump.pck` extracted with `dpkg-deb -x` from the previous Click.

```sh
app=build/aarch64-linux-gnu/app
scripts/test-game.sh "$app"
scripts/compare-frames.sh "$app/godot-editor" "$before" "$app/circle_jump.pck"
```

Five PNGs matched byte for byte with fixed timing and the same random seed. The test samples the menu, orbit, pause, resume and flight. It does not cover every theme, animation frame or device.

Both architectures passed `click-review`. The two builds contained identical game packs. The tests execute each pack in the build host's Godot editor. Running the AMD64 Click in Lomiri, testing 24.04-1.x and measuring physical devices remain open.
