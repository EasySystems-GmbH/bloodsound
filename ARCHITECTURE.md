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
| `src/core` | Errors, parameters, `Tempo`, `Form`, written notation (`Part`), drum patterns, step patterns (`Line`), reading and writing MIDI and MusicXML | `pkg/audio` |
| `src/music` | `Instrument` and the instruments, sample maps, effects, `Mix`, `Piece` | core |
| `src/verify` | Findings and the verdict, the note listing, the sound picture, the film, comparing two versions | core, music |
| `src/host` | WAV and PNG files, loading recordings, the shared command line | everything above |
| `src/cli`, `src/examples` | Executables | everything above |

`tools/` holds `catalog` and uses only the standard library. Blood's package file declares the batches; `./scripts/bloodsound dag` fails if an earlier one uses a later one.

## Time

`Tempo` maps score beats to nanoseconds. It integrates tempo ramps and adds holds, so a ritardando or fermata moves every later event in every part, and hands cannot drift apart. `Form` names sections and converts bar and beat to time. Bar 0 is the pickup. A beat is a quarter note in every time signature; `Form.bar_beats` says how many a bar holds, and everything that counts bars asks it.

`Part` notation is checked at every bar line. `Line` runs on a fixed step grid with swing and is meant for electronic patterns; it does not follow tempo ramps.

`import` reads a file into `ImportedScore`, puts each beat on the grid that fits it best (sixteenths, triplets or thirty-seconds), sorts overlapping notes into voices and writes ordinary `Part` text. A MusicXML score keeps its exact values, its repeats are written out in playing order, and grace notes take their time from the note before or the main note. What is left out is listed.

`score` goes the other way. `Piece.written` turns nanoseconds back into beats and quantizes them, so humanized notes return to their written values; `Piece.played` keeps the performance and gives MIDI a tempo map in quarter-beat steps. A test reads both back with the importer.

## Sound

`Mix.play` renders notes through one `Instrument` into one bus: 48 kHz stereo 32-bit float. `BusOptions` sets gain, pan, width, effects and ducking. `Piece.bounce` sums and masters once:

| Kind | Mastering |
|---|---|
| `Song` | Loudness target, true-peak ceiling, short edge fades |
| `Loop` | As `Song`; tails wrap onto the start so the seam is continuous |
| `Effect` | True-peak ceiling only, because loudness is not meaningful for short hits |

Recorded instruments work in two steps, because a piece may not touch files. `Mix.play_recorded` orders a bus with a `SampleMap`: which recording answers which key and velocity. The host then reads just the recordings those notes need, decodes them (`decode_flac` is in core) and fills the bus. Takes alternate on repeated notes, each starts at its measured onset, and keys between two recordings are resampled by at most a few semitones.

Bowed and blown instruments set `SampleMap.sustained`. Their recordings differ by 20 dB or more between layers, so each is measured and brought to one level, and velocity alone sets the loudness. A note starts where the tone has reached half its level, because soft bows swell for seconds, and loops with a crossfade when it is longer than the recording. A slur crossfades into the next recording past its attack, with a short glide. `SampleMap.strokes` holds separate recordings for short and plucked notes; a note shorter than 170 ms takes the short set by itself.

Resampling uses one precomputed windowed-sinc kernel per playback speed. The host plays up to four buses at once and splits busy ones into shares; the split depends on the music, not the machine, so the samples stay the same everywhere.

Every piece also has a 5.1 mix (`--surround`). A bus keeps its stereo signal before panning, so the two mixes place it independently: stereo by `pan`, surround by `BusOptions.place`, or across the front speakers when no place is given. Neighbouring speakers share a source at equal power. The reverb share of each bus also feeds a later, darker hall in the rear speakers. Loudness follows BS.1770 over all channels, and one limiter turns them down together so nothing moves in the room. `Mix.travel` moves a bus along waypoints, with the speaker gains blended in short steps. There is no Atmos.

`--headphones` places the same buses around a head. Each channel reaches both ears with its own delay and shadow, after the formulas of Woodworth and of Brown and Duda for a sphere, and by way of four walls. No measured ears are used, so front and back are told apart only by a darker tone.

The modelled piano is additive: up to 72 stretched partials per key on one to three detuned strings, which beat, fall quickly and then sing. Felt hardness sets the spectrum from velocity. One fixed soundboard response shapes every key differently in each ear, and the case adds a thump. The drum kit uses falling sine modes for heads, clusters of inharmonic modes for cymbals and shaped noise for sticks and wires. The recorded grand adds what the Salamander pack holds besides the notes: the noise of each key coming up, the resonance a damper leaves, and the pedal. With the pedal down, `ring_open_strings` runs the bus through one resonator per partial of the undamped strings. Two buses under the same pedal share its noise.

Other vowels and the women's choir come from the recorded singer: per note, filters with zeros on his four formants and poles on the wanted ones (`VoiceShape`).

Strings, choir, mallets, the electronic drum rack and the synthesizer come from `pkg/audio`.

`Mix.automate`, `Mix.in_room` and `Mix.group` only note what is wanted. When every bus has its sound, the host calls `Mix.settle`, which applies moving controls, convolves rooms and replaces the members of a group by one bus. So the order in which a piece inserts buses does not matter, and everything after it, from `verify` to the film, sees ordinary buses. A group has one place in 5.1.

Own recordings are ordered like instruments, by `Mix.play_takes`; paths must lie inside the repository. `Take.edit` is pure. A voice is changed by PSOLA: YIN follows its pitch, `pulses` cuts it into single vibrations where each resembles the last most, and `resing` sets them closer, wider, twice or not at all. Reading each vibration faster or slower moves the formants instead of the pitch. Anything else goes through the phase vocoder of `pkg/audio`. Noise is learnt from the quietest tenth of a take and turned down per band.

The amplifier runs two tube stages at four times the rate, so overtones do not fold back, and returns the bus at the loudness it came in with.

Before the limiter, `polish` compares five ranges of the loud parts with seventeen released songs and goes `Target.balance` of the way there, by 5 dB at most; a range that is nearly empty is left alone, so a flute gets no rumble. `Target.density` holds the sum together and rounds peaks at four times the rate. The 5.1 master gets the same balance, but no rounding. `LowEnd` supplies what pickups and overhead microphones do not hear: the octave below 80 Hz.

## Film

`Film.new` takes a piece and its 5.1 master. `Film.frame` is a pure function of the frame number, so the host draws frames on several threads and writes them in order to stdout, where `ffmpeg` encodes them. Soft light is added on a layer of one third the size (`Glow`), then sharp strokes are drawn on the full frame. Letters are strokes too: `lettering.blood` holds an alphabet of capitals with western European accents, and leaves a gap for anything else. A bus that stands still spreads its notes by pitch across its width; that spread is for the eye, not the sound.

## What is not modelled

Strings ring along only under the pedal, not under keys held down in silence, and only with the recorded piano. Repeated notes do not reuse a string that is still sounding. All choirs are one recorded man, multiplied and reshaped. Import leaves out slurs, hairpins and cue notes. Voice tools follow one voice at a time; stretched music loses some sharpness in its attacks. The sample packs hold no recorded halls. `in_room` takes a file of your own, or a dry click from a pack, as `voice_lab` does.

## Checking

`./scripts/bloodsound check` verifies only pieces whose built program or recordings changed since they were `CLEAN`. That is safe because builds are reproducible bit for bit. `check --all` and CI verify everything.
