# Circle Jump for Ubuntu Touch

Circle Jump is a one-touch arcade game by [KidsCanCode](https://github.com/kidscancode/circle_jump), with an Ubuntu Touch port by Abdurrahmaan Iqbal and contributors. Time your jumps to land on the next ring. Quick landings raise the score multiplier. Complete an orbit and the multiplier returns to 1×. Rings with a countdown end the run after three laps.

Version 2.1.0 uses Godot 3.6.2 in GLES2 mode and launches through Lomiri's XWayland integration. It targets the Ubuntu Touch 24.04-1.x Click framework and the 24.04-2.x series. Use 24.04-1.3 or later on the 1.x series for the X11 application launch improvements. The ARM64 build was installed and tested on an Ubuntu Touch 24.04-2.x PDK image. [UBports 24.04-1.3 release notes](https://ubports.com/blog/ubports-news-1/ubuntu-touch-24-04-1-3-release-and-updates-on-ubuntu-touch-24-04-2-0-3996) · [24.04-2.x app compatibility](https://forums.ubports.com/topic/12474/changes-in-ubuntu-touch-24.04-2.0-for-app-developers)

## Build a Click

Install [Clickable](https://clickable-ut.dev/) 8.10 or later on a Linux build host. From the repository root, build for your target architecture.

```sh
clickable build --arch arm64
clickable build --arch amd64
```

Find the packages under `build/*/app/`. Run `clickable install --arch arm64` with an ARM64 phone or emulator connected through ADB. For a desktop preview, open `circle_jump/project.godot` in Godot 3.6.2. Click, tap or press Space to jump. Pause from the game screen or with Escape.

The first package build downloads the Godot editor and release templates from the official Godot release, verifies their SHA-512 digests and exports the game pack from source. Set `CIRCLE_JUMP_GODOT_CACHE` to a directory inside the checkout to reuse downloads across clean builds and architectures.

## Saved scores and settings

The package keeps the original application ID. On Ubuntu Touch, saved games use `~/.local/share/circlejump.abmyii/` so they can be written under Click confinement. If you have an older `highscores.save` or `settings.save` backup, copy it into that directory while the game is closed. Standalone installations also look for saves in the original Godot project data directory.
