# Cue Club 2 for macOS

Play **Cue Club 2: Pool & Snooker** on Apple silicon with a native macOS launcher and a built-in ARM64 game runtime.

[Download the macOS wrapper v1.0.0](https://github.com/ProfDrLuigi/MacRecomp_Cue_Club_2/releases/download/v1.0.0/Cue-Club-2-1.0.0-macos-arm64.zip) · [Release notes and checksum](https://github.com/ProfDrLuigi/MacRecomp_Cue_Club_2/releases/tag/v1.0.0)

## Features

- Offline pool and snooker, including Quick Match, practice, tournaments and local multiplayer.
- Native graphics through Metal, with an optional Metal performance HUD.
- A launcher that follows your macOS language. Choose the game language independently from twelve regional variants.
- One-time import and a Finder shortcut to the imported game files.
- Local profiles, saves and settings. Hold **Option** while opening the app to show the launcher again after enabling **Don’t show again**.
- [Quiver Launcher integration](QUIVER.md).

Steam is unnecessary during play. Steam achievements and online multiplayer are unavailable. The game may still contact cueclub.com for its own requests.

## Getting started

You need an Apple silicon Mac with macOS 26.6 or later, a Metal 4 capable GPU and your own installed copy of Cue Club 2 from **23 January 2026**. Allow about 200 MB for the local import and runtime, plus space for saves and caches.

1. Extract the ZIP and open **Cue Club 2.app**.
2. Select **Import game…** and choose the installed Windows game folder containing `cueclub2.exe`, `audio`, `gfx` and `txt`. An existing full PCNative Cue Club 2 Mac app of the same build also works.
3. Choose the game language and press **Play**.

The wrapper checks the game build and copies the required files to `~/Library/Application Support/PCNative/Cue Club 2/Imported/Contents/Resources/GameData`. The original installation stays intact. The game stores profiles, saves and logs in the parent `PCNative/Cue Club 2` support folder.

The release includes the native runtime and its dependencies. The player supplies the game files. No compiler is required. The app is ad-hoc signed.

## Screenshots

![Cue Club 2 launcher with an imported game](screenshots/launcher.png)

![Main menu on Apple silicon](screenshots/main-menu.png)

![Quick Match with pool and snooker modes](screenshots/quick-match.png)

## Credits

Cue Club 2 belongs to its original developers and publishers. This independent wrapper uses the [PCNative port](https://github.com/ProfDrLuigi/PCNative/tree/main/ports/cue-club-2), wintomac, DXVK, MoltenVK, SDL and FAudio. See [development notes](dev/README.md) and the bundled license notices.
