# Wrapper development

The app packages the existing PCNative ARM64 host for the 23 January 2026 build. Source for the launcher, importer, packaging script and the data hash manifest is included here. The original game files and private native build products stay outside Git.

## Packaging

Use a signed local Cue Club 2 app built from the [PCNative offline port](https://github.com/ProfDrLuigi/PCNative/tree/main/ports/cue-club-2) and the corresponding library notices. Build on Apple silicon using the macOS SDK and Swift compiler.

```sh
python3 -B dev/package.py \
  --local-app "/path/to/full/Cue Club 2.app" \
  --licenses "/path/to/runtime/Licenses" \
  --output "/path/to/build/Cue Club 2.app"
```

The packaging script verifies the input signature, the ARM64 host and the two mapped C runtime dependencies. The app ships with the launcher, host, native frameworks, runtime dependencies, icon, license notices and a manifest of 828 game data hashes. The game executable and the audio, graphics and text directories are supplied at import. The game runs from a private runtime directory under the selected data root, as required by the host. A fresh copy of the bundled host and frameworks is prepared on launch.

## Validation

- Verified the signed wrapper and both ARM64 executables after extracting the distribution ZIP.
- Imported the full local Mac app and checked the Windows-folder path with a temporary test input matching the pinned original executable hash. Both produced identical game images.
- Rejected an incompatible executable and missing game data. The previous installation still passed verification.
- Repeated preparation without the original source folder. The direct launch and the graphical launcher reached the game on an M4 Max running macOS 27.3. Tested with the Metal HUD enabled, dummy audio and an isolated diagnostic profile.
- The launcher UI follows the macOS language. The game language picker preserves the separate in-game choice.
