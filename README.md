# Circle Jump Pulse

![Circle Jump Pulse icon](click/icon.png)

**Circle Jump Pulse** is a community fork for Ubuntu Touch. Tap when the ship points toward the next ring. Quick landings raise the score multiplier. Complete an orbit and the multiplier returns to 1×. Rings with a countdown end the run after three laps.

## Credits

- **Original game by KidsCanCode.** [Original Circle Jump source code](https://github.com/kidscancode/circle_jump)
- **Original Ubuntu Touch port by Abdurrahmaan Iqbal (abmyii) and contributors.** [Ubuntu Touch port source code](https://gitlab.com/abmyii/ubports-circle-jump)

## Upstream history and changes

The main branch preserves the original Ubuntu Touch port’s Git history. [Compare the upstream baseline with v0.0.1-alpha](https://github.com/SovaDevLabs/circle-jump-pulse/compare/36722f13844b7c7bc6ac21850091f4de21219f1a...v0.0.1-alpha) or [review the four commits](review/README.md).

The earlier single-commit upload is preserved in the [snapshot archive](https://github.com/SovaDevLabs/circle-jump-pulse-snapshot). If you cloned that repository before the migration, make a fresh clone to pick up the restored ancestry and release tag. The restored tag has the same source-file contents as the alpha upload and preserves the original executable modes.

## AI assistance

Parts of the Pulse fork were developed with assistance from **ChatGPT Codex (GPT-6.2 Sol)**. Codex helped with Ubuntu Touch packaging, selected gameplay and UI changes, performance tuning, automated checks, emulator testing and the repository migration. The new launcher icon was made with OpenAI ImageGen. The original game and Ubuntu Touch port are credited above. The Ubuntu Touch port’s original Git commits and authorship are preserved in this repository.

## 0.0.1-alpha.5 fixes missed jumps

If the ship disappears and the game keeps waiting, update in [OpenStore](https://open-store.io/app/circlejumppulse.sovadev/) or [download the Click for your device](https://github.com/SovaDevLabs/circle-jump-pulse/releases/tag/v0.0.1-alpha.5). Your saved scores and settings carry over.

On scaled displays, Godot could miss the signal that the ship had left the screen. The game now checks its position against the playfield edges on each physics tick during a jump. A miss shows the results or prompts for a name if the score qualifies. You can play again or return to the main menu.

The regression test reproduced the hang in alpha.4 at 1080 × 2277. It now launches the ship in all four directions, checks the results and replay buttons, saves a qualifying score, and verifies that a lower score leaves a full leaderboard unchanged. The suite also runs through 100 restarts. GitHub Actions runs it at 480 × 854, 720 × 1600 and 1080 × 2277 for every package.

[Changes since alpha.4](https://github.com/SovaDevLabs/circle-jump-pulse/compare/v0.0.1-alpha.4...v0.0.1-alpha.5) · [Test script](tests/regression.gd)

## 0.0.1-alpha.4 fixed startup on ARM

On an ARM64 phone running Ubuntu Touch 24.04-1.6, the native Wayland runtime in alpha.3 reported framebuffer and shader errors and crashed. The system stopped the app before the X11 fallback could open its window. Alpha.4 starts the official Godot 3.6.2 X11 runtime directly through Lomiri’s XWayland integration. The ARM packages are smaller because they ship a single runtime.

The launcher and engine match alpha.2 byte for byte. The game pack matches alpha.3, retaining direct rendering, the ring optimizations, artwork and controls. The 60 FPS target is unchanged. Actual frame rates on phones still depend on the graphics driver.

The ARM64 emulator passed an upgrade from alpha.3, three cold starts and a jump onto the next ring. The packaged ARM64 and ARMHF executables passed all 27 checks with drawing enabled, using QEMU for ARMHF. CI extracts each Click and verifies that the launcher starts X11 exactly once even when both display variables are set.

[Frame times and test procedure](review/rendering.md) · [Compare with alpha.3](https://github.com/SovaDevLabs/circle-jump-pulse/compare/v0.0.1-alpha.3...v0.0.1-alpha.4)

## 0.0.1-alpha.2 added ARMHF

Use `dpkg --print-architecture` on the phone to choose between `armhf`, `arm64` and `amd64`. A 64-bit processor can run a 32-bit Ubuntu Touch installation. The ARMHF package targets ARMv8-A. Older ARMv7-only CPUs remain unverified. A community tester [confirmed alpha.2 on a Redmi 9C NFC](https://github.com/SovaDevLabs/circle-jump-pulse/issues/1#issuecomment-7686698119). Frame times for alpha.3 on that phone are still unknown.

## 0.0.1-alpha.1 technical update

The ship now accepts a touch with any contact ID, a left click or Space. A jump on the first frame uses the same direction as the ship. The camera and rings stop triggering constant redraws in menus and on pause. The 2D game also uses smaller shadow buffers.

On the ARM64 Ubuntu Touch emulator, game-process PSS on the first orbit fell from **306.9 to 149.9 MiB**. Paused CPU usage fell from **99.2% to 3.7% of one core**. CPU usage during play stayed similar. Five reference frames matched the published alpha byte for byte.

[Measurements, test commands and limits](review/performance.md) · [GitHub Actions](https://github.com/SovaDevLabs/circle-jump-pulse/actions/workflows/ubuntu-touch.yml)

## Published 0.0.1 alpha

Circle Jump Pulse uses Godot 3.6.2 in GLES2 mode and launches through Lomiri’s XWayland integration. The packages target Ubuntu Touch 24.04-1.3 and newer 24.04-1.x releases, as well as 24.04-2.x. [UBports 24.04-1.3 release notes](https://ubports.com/blog/ubports-news-1/ubuntu-touch-24-04-1-3-release-and-updates-on-ubuntu-touch-24-04-2-0-3996) · [24.04-2.x app compatibility](https://forums.ubports.com/topic/12474/changes-in-ubuntu-touch-24.04-2.0-for-app-developers)

- [GitHub release and Click packages](https://github.com/SovaDevLabs/circle-jump-pulse/releases/tag/v0.0.1-alpha)
- [OpenStore listing](https://open-store.io/app/circlejumppulse.sovadev/)

### Original alpha verification and known limits

On a fresh Ubuntu Touch emulator, Lomiri can display a gesture tutorial over the game. While the hint about swiping from the top was visible, some test taps never reached Godot. Check for this overlay if input stops responding. In a separate run, two virtual touchscreen taps started the game and landed the ship on the next ring for one point and a 2× multiplier.

| Target | Coverage |
| --- | --- |
| Ubuntu Touch 24.04-2.x, ARM64 | All four commits leading to the alpha built as Click packages, passed `click-review`, and smoke-launched in the PDK. The published alpha also installed and launched through Lomiri. |
| AMD64 | The release package built and passed `click-review`. Runtime testing is pending. |
| Ubuntu Touch 24.04-1.x and physical phones | Runtime testing is pending. Performance on phone hardware has yet to be measured. |

The ARM64 and AMD64 packages on the restored release have the same SHA-256 digests as the original release assets.

## Build a Click

Install [Clickable](https://clickable-ut.dev/) 8.10 or later on a Linux build host. From the repository root, build for your target architecture.

```sh
clickable build --arch arm64
clickable build --arch armhf
clickable build --arch amd64
```

Find the packages under `build/*/app/`. The source code is distributed under the [MIT License](LICENSE). Run `clickable install --arch arm64` with an ARM64 phone or emulator connected through ADB. For a desktop preview, open `circle_jump/project.godot` in Godot 3.6.2. Click, tap or press Space to jump. Pause from the game screen or with Escape.

The first package build downloads the official Godot editor and release templates, verifies their SHA-512 digests and exports the game pack from source. Set `CIRCLE_JUMP_GODOT_CACHE` to a directory inside the checkout to reuse downloads across clean builds and architectures.

## Saved scores and settings

This fork installs separately under `circlejumppulse.sovadev`. On Ubuntu Touch, it keeps saves in `~/.local/share/circlejumppulse.sovadev/`. If you have an older `highscores.save` or `settings.save` backup, copy it into that directory while the game is closed. Standalone installations also look for saves in the original Godot project data directory.
