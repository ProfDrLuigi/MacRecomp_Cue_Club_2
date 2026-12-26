# Quiver Launcher

[Release v1.0.0](https://github.com/ProfDrLuigi/MacRecomp_Cue_Club_2/releases/tag/v1.0.0) · [Manifest](recomplauncher.json)

The ZIP contains `Cue Club 2.app` and `recomplauncher.json` at its root. Select the installed **Cue Club 2** folder for the 23 January 2026 Windows build. The importer validates the executable and the game files before committing the local copy.

- Preparation uses `--prepare --home={data} --game={input:game}`. A repeat preparation with only `--home={data}` verifies the existing copy.
- Launch uses `--play --home={data}`. Optional arguments select the game language and Metal HUD.
- The imported game resides in `{data}/Imported/Contents/Resources/GameData`. The native host keeps saves, settings and logs in `~/Library/Application Support/PCNative/Cue Club 2`. This is also the standalone app’s save location.

The manifest passed the RecompLauncher JSON schema check. The preparation and direct launch commands were tested locally. The Quiver application itself has not been tested.
