# Architecture

```text
Params -> Form + Parts -> Instruments -> Buses -> Mix -> Master
                 |                         |              |
               notes                    picture         verify
```

A piece implements `Composer`. `bind` declares its controls, so `--params` answers without synthesis. `compose` returns a `Piece`: title, form, mix and loudness target. Nothing below the host batch touches a file.

## Batches

| Batch | Owns | May use |
|---|---|---|
| `src/core` | Errors, parameters, `Tempo`, `Form`, written notation (`Part`), drum patterns, step patterns (`Line`) | `pkg/audio` |
| `src/music` | `Instrument` and the instruments, sample maps, effects, `Mix`, `Piece` | core |
| `src/verify` | Findings and the verdict, the note listing, the sound picture | core, music |
| `src/host` | WAV and PNG files, loading recordings, the shared command line | everything above |
| `src/cli`, `src/examples` | Executables | everything above |

`tools/` holds `catalog` and uses only the standard library. Blood's package file declares the batches; `./scripts/bloodsound dag` fails if an earlier one uses a later one.

## Time

`Tempo` maps score beats to nanoseconds. It integrates tempo ramps and adds holds, so a ritardando or fermata moves every later event in every part, and hands cannot drift apart. `Form` names sections and converts bar and beat to time. Bar 0 is the pickup.

`Part` notation is checked at every bar line. `Line` runs on a fixed step grid with swing and is meant for electronic patterns; it does not follow tempo ramps.

## Sound

`Mix.play` renders notes through one `Instrument` into one bus: 48 kHz stereo 32-bit float. `BusOptions` sets gain, pan, width, effects and ducking. `Piece.bounce` sums and masters once:

| Kind | Mastering |
|---|---|
| `Song` | Loudness target, true-peak ceiling, short edge fades |
| `Loop` | As `Song`; tails wrap onto the start so the seam is continuous |
| `Effect` | True-peak ceiling only, because loudness is not meaningful for short hits |

Recorded instruments work in two steps, because a piece may not touch files. `Mix.play_recorded` orders a bus with a `SampleMap`: which recording answers which key and velocity. The host then reads just the recordings those notes need, decodes them (`decode_flac` is in core) and fills the bus. Takes alternate on repeated notes, each starts at its measured onset, and keys between two recordings are resampled by at most a few semitones.

Bowed and blown instruments set `SampleMap.sustained`. Their recordings differ by 20 dB or more between layers, so each is measured and brought to one level, and velocity alone sets the loudness. A note starts where the tone has reached half its level, because soft bows swell for seconds, and loops with a crossfade when it is longer than the recording. There is no true legato: notes overlap by their release.

Every piece also has a 5.1 mix (`--surround`). A bus keeps its stereo signal before panning, so the two mixes place it independently: stereo by `pan`, surround by `BusOptions.place`, or across the front speakers when no place is given. Neighbouring speakers share a source at equal power. The reverb share of each bus also feeds a later, darker hall in the rear speakers. Loudness follows BS.1770 over all channels, and one limiter turns them down together so nothing moves in the room. There is no Atmos and no headphone (binaural) rendering.

The modelled piano is additive: up to 72 stretched partials per key on one to three detuned strings, which beat, fall quickly and then sing. Felt hardness sets the spectrum from velocity. One fixed soundboard response shapes every key differently in each ear, and the case adds a thump. The drum kit uses falling sine modes for heads, clusters of inharmonic modes for cymbals and shaped noise for sticks and wires. Strings, choir, mallets, the electronic drum rack and the synthesizer come from `pkg/audio`.

## What is not modelled

The piano has no sympathetic resonance between keys, no half-pedalling, and repeated notes do not reuse a string that is still sounding. The recorded piano has no release or resonance samples yet. There is no MIDI or MusicXML import.
