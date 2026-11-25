# SoundFonts used by tool/music

## GeneralUser GS v2.0.3

- Author: S. Christian Collins
- Source (pinned commit): https://github.com/mrbumpy409/GeneralUser-GS/tree/684543d5e5efaef08d02be50dcda8d552478fa60
- File: `GeneralUser-GS.sf2`, SHA-256 `9575028c7a1f589f5770fccc8cff2734566af40cd26ed836944e9a5152688cfe`
- Downloaded by `build.dart` into `tool/music/.cache/` (gitignored); never committed or shipped.
- License (v2.0, `documentation/LICENSE.txt` in that repo), key terms:
  - "You may use GeneralUser GS without restriction for your own music creation, private or commercial."
  - "GeneralUser GS inherits the usage rights of the samples contained within, all of which allow full use in music production, including the ability to make profit from musical recordings created with GeneralUser GS."
  - The author asks that websites not hotlink his download files; we only fetch the pinned file for local builds.

Only the rendered audio ships in the app; the SoundFont itself is not redistributed.

## Rebuilding

```
dart run tool/music/build.dart
```

Needs FluidSynth (`FLUIDSYNTH` env var, defaults to the local 2.6.3 install) and ffmpeg with libvorbis on PATH.
Chirps, SFX and ambience are synthesized in Dart (`src/sounds.dart`), so they need no samples at all.
