#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
build_dir=${1:-"${BUILD_DIR:?Set BUILD_DIR or pass an output directory}"}
target_arch=${2:-"${ARCH:?Set ARCH or pass arm64, armhf or amd64}"}
mkdir -p "$build_dir"
build_dir=$(CDPATH= cd -- "$build_dir" && pwd)
cache=${CIRCLE_JUMP_GODOT_CACHE:-"$build_dir/godot-downloads"}
mkdir -p "$cache"

release=3.6.2-stable
assets="https://github.com/godotengine/godot-builds/releases/download/$release"
templates="Godot_v${release}_export_templates.tpz"
templates_hash=11609918871f773b5945285ab24bb516af332afa3d3185bf65e51bab81195d4aec9fd235576771e4f08e5d8e4995ccce7f6f97162c56ad95171b661dd10aa08c

download() {
    filename=$1
    checksum=$2
    origin=${3:-$assets}
    verify=${4:-sha512sum}
    if ! printf '%s  %s\n' "$checksum" "$cache/$filename" | "$verify" -c --status; then
        curl --fail --location --retry 3 "$origin/$filename" -o "$cache/$filename.tmp"
        printf '%s  %s\n' "$checksum" "$cache/$filename.tmp" | "$verify" -c
        mv -f "$cache/$filename.tmp" "$cache/$filename"
    fi
}

frt_release=3.6.2-1
case "$target_arch" in
    arm64)
        template=linux_x11_arm64_release
        frt_arch=arm64
        frt_hash=0ee42d70da8e79608bb27ddc508ca0b89b83fcfd6ba27b980c8a5ca5436c4f8c
        ;;
    armhf)
        template=linux_x11_arm32_release
        frt_arch=arm32
        frt_hash=87544e5c843e7d512be6aa4516f1b6fdcc15196d94e936f4fd90d11f84c807b8
        ;;
    amd64) template=linux_x11_64_release ;;
    *) echo "Unsupported Circle Jump target: $target_arch" >&2; exit 1 ;;
esac

case "$(uname -m)" in
    x86_64)
        editor="Godot_v${release}_x11.64"
        editor_hash=b131d94494ecc2c61ba1b266b17fc1f40e0707c5d38ce88fe017b67298caf7cb0cc87210dcd44c5c36b17fad45b8587285d4d9c74d985179b1b1041ea00d4022
        ;;
    aarch64)
        editor="Godot_v${release}_linux.arm64"
        editor_hash=5c1bdeeb3b0fd024604e14046179b34b31b3629ae77f97f4fcad634c5aad2ce93366410238b1f571d21c6973fc19744e0babc36bf10c70492934e7928f819c18
        ;;
    *) echo "Run the package build inside the Linux Clickable SDK." >&2; exit 1 ;;
esac

download "$editor.zip" "$editor_hash"
download "$templates" "$templates_hash"
unzip -p "$cache/$editor.zip" "$editor" > "$build_dir/godot-editor"
chmod 755 "$build_dir/godot-editor"

# Start from a clean staging directory even on incremental builds. Old
# files must not satisfy a dependency deleted from the source tree.
source_dir=$(mktemp -d "$build_dir/project.XXXXXXXX")
trap 'rm -rf "$source_dir"' EXIT
cp "$project_dir/circle_jump/"*.gd "$project_dir/circle_jump/Main.tscn" \
    "$project_dir/circle_jump/project.godot" "$project_dir/circle_jump/export_presets.cfg" \
    "$project_dir/circle_jump/cj_icon_64.png" "$source_dir/"
cp -R "$project_dir/circle_jump/assets" "$project_dir/circle_jump/objects" \
    "$project_dir/circle_jump/UI" "$source_dir/"

# The checked-in audio imports refer to a local editor cache. Let Godot
# regenerate those paths before the dependency scan, keeping loop and WAV
# settings intact. Only the disposable project copy is modified.
sed -i '/^path=/d' "$source_dir"/assets/audio/*.import

# Use the same GLES2 export path on both hosts. Godot 3.6.2's headless
# editor reports invalid rendering handles while exporting these scenes.
export LIBGL_ALWAYS_SOFTWARE=1
set -- xvfb-run -a "$build_dir/godot-editor" --no-window --audio-driver Dummy
# Godot 3 can return success on a broken export. Reject a missing pack
# or a script/import error before it can replace the last working build.
pack="$build_dir/circle_jump.pck.tmp.pck"
rm -f "$pack"
log="$build_dir/export.log"
if ! "$@" --path "$source_dir" --export-pack "Ubuntu Touch" "$pack" >"$log" 2>&1 ||
        [ ! -s "$pack" ] || grep -Eq '^(SCRIPT ERROR|ERROR):' "$log"; then
    cat "$log" >&2
    exit 1
fi
# The official Linux runner requires X11. FRT uses the same pack via
# SDL2 and Wayland on ARM, where XWayland may only offer software GL.
mkdir -p "$build_dir/bin"
unzip -p "$cache/$templates" "templates/$template" > "$source_dir/circle-jump"
if [ "$target_arch" != amd64 ]; then
    frt="frt_${frt_release}_${frt_arch}_release.xz"
    download "$frt" "$frt_hash" "https://github.com/efornara/frt/releases/download/$frt_release" sha256sum
    xz -dc "$cache/$frt" > "$source_dir/circle-jump-wayland"
fi
for binary in "$source_dir"/circle-jump*; do
    elf=$(LC_ALL=C readelf -h -lW "$binary")
    case "$target_arch" in
        armhf) machine=ARM; loader=/lib/ld-linux-armhf.so.3 ;;
        arm64) machine=AArch64; loader=/lib/ld-linux-aarch64.so.1 ;;
        amd64) machine='Advanced Micro Devices X86-64'; loader=/lib64/ld-linux-x86-64.so.2 ;;
    esac
    if ! printf '%s\n' "$elf" | grep -Eq "Machine:[[:space:]]+$machine$" ||
            ! printf '%s\n' "$elf" | grep -Fq "[Requesting program interpreter: $loader]" ||
            { [ "$target_arch" = armhf ] && ! printf '%s\n' "$elf" | grep -Eq 'Flags:.*hard-float ABI'; }; then
        echo "Unexpected executable for $target_arch: $binary" >&2
        exit 1
    fi
done
rm -f "$build_dir/bin/circle-jump-wayland"
chmod 755 "$source_dir"/circle-jump*
mv -f "$source_dir"/circle-jump* "$build_dir/bin/"
mv -f "$pack" "$build_dir/circle_jump.pck"
cp "$project_dir/click/start-circle-jump" "$build_dir/start-circle-jump"
chmod 755 "$build_dir/start-circle-jump"
