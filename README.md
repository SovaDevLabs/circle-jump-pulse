# Circle Jump Pulse

![Circle Jump Pulse icon](click/icon.png)

**Circle Jump Pulse** is a community fork for Ubuntu Touch. Tap when the ship points toward the next ring. Quick landings raise the score multiplier. Complete an orbit and the multiplier returns to 1×. Rings with a countdown end the run after three laps.

## Credits

- **Original game by KidsCanCode.** [Original Circle Jump source code](https://github.com/kidscancode/circle_jump)
- **Original Ubuntu Touch port by Abdurrahmaan Iqbal (abmyii) and contributors.** [Ubuntu Touch port source code](https://gitlab.com/abmyii/ubports-circle-jump)

## Upstream history and changes

The main branch preserves the original Ubuntu Touch port’s Git history. [Compare the upstream baseline with v0.0.1-alpha](https://github.com/SovaDevLabs/circle-jump-pulse/compare/36722f13844b7c7bc6ac21850091f4de21219f1a...v0.0.1-alpha) or [review the four commits](review/README.md).

## 0.0.1 alpha

This edition uses Godot 3.6.2 in GLES2 mode and launches through Lomiri's XWayland integration. It targets Ubuntu Touch 24.04-1.3 and newer 24.04-1.x releases, as well as 24.04-2.x. The ARM64 build was installed and tested on a 24.04-2.x PDK image. [UBports 24.04-1.3 release notes](https://ubports.com/blog/ubports-news-1/ubuntu-touch-24-04-1-3-release-and-updates-on-ubuntu-touch-24-04-2-0-3996) · [24.04-2.x app compatibility](https://forums.ubports.com/topic/12474/changes-in-ubuntu-touch-24.04-2.0-for-app-developers)

## Build a Click

Install [Clickable](https://clickable-ut.dev/) 8.10 or later on a Linux build host. From the repository root, build for your target architecture.

```sh
clickable build --arch arm64
clickable build --arch amd64
```

Find the packages under `build/*/app/`. The source code is distributed under the [MIT License](LICENSE). Run `clickable install --arch arm64` with an ARM64 phone or emulator connected through ADB. For a desktop preview, open `circle_jump/project.godot` in Godot 3.6.2. Click, tap or press Space to jump. Pause from the game screen or with Escape.

The first package build downloads the Godot editor and release templates from the official Godot release, verifies their SHA-512 digests and exports the game pack from source. Set `CIRCLE_JUMP_GODOT_CACHE` to a directory inside the checkout to reuse downloads across clean builds and architectures.

## Saved scores and settings

This fork installs separately under `circlejumppulse.sovadev`. On Ubuntu Touch, it keeps saves in `~/.local/share/circlejumppulse.sovadev/`. If you have an older `highscores.save` or `settings.save` backup, copy it into that directory while the game is closed. Standalone installations also look for saves in the original Godot project data directory.
