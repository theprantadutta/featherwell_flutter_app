# Featherwell audio contract

Version 1. Real files drop into `assets/audio/` with no code changes as long as they follow this document. We currently produce everything ourselves with `dart run tool/music/build.dart` (MIDI → FluidSynth → ffmpeg), but the contract is written so a composer could deliver to it directly.

## How the music works in the game

Featherwell's song builds as the player sorts. Each of the six bird species is an instrument. A level opens with the forest ambience and a soft musical bed. When a flock of four birds completes, that species' instrument fades in over one bar, starting on the next bar line. Clearing the board plays the full arrangement plus a win sting.

All stems of a biome start together at volume zero and loop in lockstep, so they can never drift. The game only changes their volume.

| Species | Instrument |
| --- | --- |
| robin | flute |
| bluebird | harp |
| finch | glockenspiel |
| parakeet | marimba |
| cardinal | pizzicato strings |
| owl | soft clarinet |

The home and map screens play the current biome's bed plus two stems. No extra file is needed.

## Files per biome

```
assets/audio/<biome>/manifest.json
assets/audio/<biome>/ambience.ogg   forest sounds, follows the Sound toggle
assets/audio/<biome>/bed.ogg        musical pad, follows the Music toggle
assets/audio/<biome>/robin.ogg      one stem per species
assets/audio/<biome>/bluebird.ogg
assets/audio/<biome>/finch.ogg
assets/audio/<biome>/parakeet.ogg
assets/audio/<biome>/cardinal.ogg
assets/audio/<biome>/owl.ogg
assets/audio/<biome>/sting.ogg      win sting, not looped
```

Biomes: `meadow` (Sunny Meadow), `blossom` (Blossom Grove), `autumn` (Autumn Woods).

## Format

- Ogg Vorbis, 48 kHz, stereo, about 96 kbps.
- Every looping file in a biome (ambience, bed, six stems) is **exactly `loopSamples` samples long** and uses the same sample rate.
- One key and one tempo per biome. Loops start on beat 1 of bar 1.

## Seamless loops

- Render each loop with its reverb and delay tails **wrapped back to the start**: the tail that rings past the end of the last bar must be audible at the start of the file, exactly as it would be if the loop were played twice.
- No fades at the edges. The loop point must be inaudible.
- A reliable way to do this: render the part twice in a row plus a tail, then keep samples `[L, 2L)`.

## Loudness and balance

- Export the stems **at their mix levels** straight from the session. Do not normalize each stem on its own: a quiet pad must stay quiet, and seven stems normalized separately sum far too loud.
- The full mix (bed plus all six stems) lands at **-16 to -18 LUFS integrated**, with a **true peak no higher than -1 dBTP**.
- Every stem must sound good **alone and in any combination** with the others: the player can complete flocks in any order.
- `gainDb` in the manifest is only for small trims, not for balancing the mix.
- The ambience sits under the music. The player can mute music and keep the forest, so it must also stand alone.

## Sting

- In the biome's key, resolving on the tonic.
- It starts on a bar line of the running loop. `offsetBeats` is how many beats of pickup the file has before its downbeat (0 if none). The game starts the file that many beats before the next bar line.

## Chirps

- One root chirp per species, so each bird has its own voice: `assets/audio/sfx/chirp_<species>.ogg`.
- Each is recorded at the root note of the scale (`chirpRootMidi` in the chirps manifest).
- The game pitches chirps to a random note of the biome's pentatonic scale, keeping shifts within about **±7 semitones** so they never sound chipmunky. Keep chirps short (under 0.4 s) and dry.

## Sound effects

`assets/audio/sfx/`, Ogg Vorbis 48 kHz (mono or stereo), short and soft, no clipping:

| File | Moment |
| --- | --- |
| `flap.ogg` | take-off / flight |
| `tap.ogg` | tapping a branch |
| `egg_crack.ogg` | egg cracks |
| `hatch_peep.ogg` | chick pops out |
| `yawn.ogg` | sleepy bird wakes (yawn) |
| `wake_stretch.ogg` | wake-up stretch |
| `ui_click.ogg` | buttons |
| `star.ogg` | star pops on level complete |
| `feather_tick.ogg` | feather counter ticks |
| `invalid.ogg` | invalid move: a soft "hm", never a buzz |
| `flyoff_whoosh.ogg` | flock flies away |

## Manifests

`assets/audio/<biome>/manifest.json`:

```json
{
  "contractVersion": 1,
  "biome": "meadow",
  "key": "F major",
  "scale": [65, 67, 69, 72, 74],
  "bpm": 100,
  "beatsPerBar": 4,
  "barsPerLoop": 16,
  "sampleRate": 48000,
  "loopSamples": 1843200,
  "ambience": { "file": "ambience.ogg", "gainDb": 0 },
  "bed": { "file": "bed.ogg", "gainDb": 0 },
  "stems": {
    "robin": { "file": "robin.ogg", "gainDb": 0 },
    "bluebird": { "file": "bluebird.ogg", "gainDb": 0 },
    "finch": { "file": "finch.ogg", "gainDb": 0 },
    "parakeet": { "file": "parakeet.ogg", "gainDb": 0 },
    "cardinal": { "file": "cardinal.ogg", "gainDb": 0 },
    "owl": { "file": "owl.ogg", "gainDb": 0 }
  },
  "sting": { "file": "sting.ogg", "offsetBeats": 1, "gainDb": 0 }
}
```

- `scale`: the pentatonic notes (MIDI numbers) chirps are pitched to.
- `loopSamples` must equal `sampleRate × 60 / bpm × beatsPerBar × barsPerLoop`.

`assets/audio/sfx/manifest.json`:

```json
{
  "contractVersion": 1,
  "chirpRootMidi": 77,
  "maxShiftSemitones": 7,
  "chirps": { "robin": "chirp_robin.ogg", "...": "..." },
  "sfx": { "flap": "flap.ogg", "...": "..." }
}
```

## Checklist before delivery

- [ ] All looping files in a biome are exactly `loopSamples` long.
- [ ] Looping the full mix 3 times has no click, gap or swell at the seam.
- [ ] Full mix: -16 to -18 LUFS integrated, ≤ -1 dBTP.
- [ ] Every stem works solo and in any combination.
- [ ] The sting resolves on the tonic and its `offsetBeats` is correct.
- [ ] `contractVersion` is set.
