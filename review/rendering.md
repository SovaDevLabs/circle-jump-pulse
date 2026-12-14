# Frame times in 0.0.1-alpha.3

Alpha.4 keeps the game pack measured here and uses the official X11 runtime on all architectures. The native Wayland launcher described below shipped only in alpha.3. See the [startup fix](../README.md#001-alpha4-fixes-startup-on-arm).

## First orbit at 720 × 1280

| Software renderer | Alpha.2 median | Alpha.3 median | Alpha.2 p95 | Alpha.3 p95 |
| --- | ---: | ---: | ---: | ---: |
| llvmpipe | 5.058 ms | 2.980 ms | 7.005 ms | 4.469 ms |
| softpipe | 172.706 ms | 106.971 ms | 174.652 ms | 108.165 ms |

These are medians of [three alternating runs per build](frame-times.csv) on the same Ubuntu Touch 24.04-2.x ARM64 emulator with two virtual CPUs. Both game packs ran in the same official Godot 3.6.2 ARM64 X11 player under Xvfb. The results isolate the direct rendering and ring changes. They do not measure the Wayland driver or a phone.

The median frame took 41% less time with llvmpipe and 38% less time with softpipe. The slowest software path still averages about 9 FPS. A 60 Hz display needs a frame every 16.7 ms. The shipped game targets 60 FPS. Only the benchmark removes the cap and requests vsync off.

## What changed

- GLES2 draws the 2D game directly into the window. An opaque background and two black margins cover the frame, so the engine can skip the extra clear and full-screen copy. The same transform maps the 480 × 854 playfield and touch coordinates to the window.
- The ring shader reaches 149.8 pixels from the center of the 400 × 400 source. A centered 304 × 304 region includes its full glow and filtering padding. It shades 42% fewer pixels per unclipped sprite, including the capture flash.
- On ARM, the launcher tries [FRT 3.6.2-1](https://github.com/efornara/frt/releases/tag/3.6.2-1) with the system SDL2 library and native Wayland. The device EGL driver determines whether hardware acceleration is available. The launcher falls back to X11 when Wayland or the runtime is missing or fails to start.
- FRT translates the primary tap to a mouse press through SDL. Since this backend does not forward focus loss, an installed Wayland game also pauses after a gap of at least 750 ms between physics ticks. A long system stall can trigger the same pause.

## Reproduce the timing test

Extract each ARM64 Click with `dpkg-deb -x` into `alpha2` and `alpha3` on an ARM64 Linux host with Mesa, Xvfb and Xauth. From this checkout run the following command.

```sh
export LIBGL_ALWAYS_SOFTWARE=1
for driver in llvmpipe softpipe; do
    for run in 1 2 3; do
        for pack in alpha2 alpha3; do
            GALLIUM_DRIVER="$driver" xvfb-run -a -s '-screen 0 720x1280x24' \
                alpha2/lib/aarch64-linux-gnu/bin/circle-jump --audio-driver Dummy \
                --resolution 720x1280 --main-pack "$PWD/$pack/circle_jump.pck" \
                --script "$PWD/review/frame-times.gd"
        done
    done
done
```

The [benchmark](frame-times.gd) seeds the first orbit, warms up for one second, then times completed draws for at least three seconds and 24 frames using the monotonic clock. The p95 column reports the frame interval exceeded by about 5% of frames. Do not use `--fixed-fps` for timing.

## Device checks

The ARM64 emulator uses software rendering by default. The native Wayland path also needs testing on physical phones, including the Redmi 9C NFC. If reporting stutter, include the Ubuntu Touch build, the result of `dpkg --print-architecture`, and whether it happens during steady orbit, ring capture or both.
