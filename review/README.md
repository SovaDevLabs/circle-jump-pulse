# Review the 0.0.1 alpha changes

Circle Jump Pulse continues [abmyii’s Ubuntu Touch port at `36722f1`](https://gitlab.com/abmyii/ubports-circle-jump/-/commit/36722f13844b7c7bc6ac21850091f4de21219f1a). The original game is [KidsCanCode’s Circle Jump](https://github.com/kidscancode/circle_jump).

[Compare the upstream baseline with v0.0.1-alpha](https://github.com/SovaDevLabs/circle-jump-pulse/compare/36722f13844b7c7bc6ac21850091f4de21219f1a...v0.0.1-alpha) on GitHub.

1. [Build Ubuntu Touch 24.04 packages from source](https://github.com/SovaDevLabs/circle-jump-pulse/commit/0da3fe0ec3d20d757a40dcd8646d600d7a100fa9)
2. [Fix jump progression and add pause and quick retry](https://github.com/SovaDevLabs/circle-jump-pulse/commit/925077b90226e4c6a217ac45742cbc4d42fda26f)
3. [Reduce idle rendering and trail updates](https://github.com/SovaDevLabs/circle-jump-pulse/commit/491cb1f5633d6ee910235d08f44e8d4ada7462bd)
4. [Brand Circle Jump Pulse for its 0.0.1 alpha release](https://github.com/SovaDevLabs/circle-jump-pulse/commit/2c4c58b67225a7ea02a609af27dbeac857a459c7)

The release tag points to the exact source tree used for the published alpha. The old GitHub snapshot and its documentation remain available in the [snapshot archive](https://github.com/SovaDevLabs/circle-jump-pulse-snapshot).

To inspect the history locally, clone this repository normally.

```sh
git clone https://github.com/SovaDevLabs/circle-jump-pulse.git
cd circle-jump-pulse
git log --reverse --oneline 36722f1..v0.0.1-alpha
git diff 36722f1..v0.0.1-alpha
```
