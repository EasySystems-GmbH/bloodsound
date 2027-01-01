---
name: bloodsound
description: Compose, arrange, render and check music and sound effects in Blood. Use for writing a known tune or an original piece as code, changing its tempo, notes, instruments or mix, building an instrument, making seamless loops and one-shot sounds, and measuring a WAV.
---

# bloodsound

Run commands from the repository root. Run `./scripts/bloodsound setup` once, and `./scripts/bloodsound samples starter` for a recorded piano (190 MB) or `samples all` for every instrument (about 2.1 GB); ask the person before downloading.

## From a request to a piece

1. **Find the music.** For a known tune, write down key, meter, pickup and the melody bar by bar before coding. Use only public-domain or original music.
2. **Start the file.** `./scripts/bloodsound new <name>` copies a working two-hand piano piece. With a MIDI, MusicXML or `.mxl` file, use `import <file> <name>` instead and read its notes on what was left out.
3. **Lay out the form.** Meter, pickup, named sections and a bar at the end for the last chord to ring out.
4. **Write the melody alone.** Run `notes` and compare it with your source. Fix pitch and rhythm before harmony.
5. **Add the accompaniment**, then dynamics, then timing (`ramp`, `hold`, `humanize`).
6. **Check.** `verify` until `CLEAN`, then look at `picture`.
7. **Deliver.** `render <name> out.mp3`. Say what you checked and that a person should listen.

## Written notation

`part.write(form, first_bar, text)` takes bars separated by `|`.

| Write | Meaning |
|---|---|
| `C4:q` `F#3:e` `Bb4:h.` | Pitch, then length: `w h q e s t x`, with `.` for dotted and `3` for triplets (`e3`). C4 is middle C |
| `C4:h+q` `C4:h~` | Tied lengths; `~` ties to the next note, also across a bar line |
| `[C4 E4 G4]:h` | Chord |
| `r:q` | Rest |
| `C4:q>` `C4:q'` `C4:q_` | Accent, staccato, tenuto |
| `pp p mp mf f ff` | Dynamic from here on |
| `p < C4:w f` | Grow (`<`) or fade (`>`) until the next dynamic, also inside one long note |
| `( C4:q D4:q )` | Slur: joined without a new attack |
| `pizz` `arco` | Pluck the strings; bow them again |
| `*` `*half` `*up` | Pedal change; half a change, which keeps the bass; pedal up until the next `*`. Pass `part.pedal` to the piano |

Every bar must add up. A mistake fails with the bar number. More in [references/writing.md](references/writing.md).

## Timing

```blood
form.pickup_beats = 1.0                        // bar 0 has one beat
form.ramp((31u32, 1.0), (32u32, 1.0), 52.0)    // slow to 52 bpm across bar 31
form.hold(30u32, 1.0, 1.5)                     // fermata: 1.5 extra beats
part.humanize(7.0, 0.03, 21)                   // ms, velocity spread, seed
```

Other time signatures: `Form.in_time(120.0, 7u32, 8u32)?` starts in 7/8, `form.change_time(9u32, 3u32, 4u32)?` changes to 3/4 from bar 9. A beat stays a quarter note, so 7/8 holds 3.5 beats.

Set time signatures, ramps and holds **before** writing parts: notes take their time when written.

## Instruments

| Sound | Use |
|---|---|
| Grand piano, recorded | `mix.play_recorded("right", notes, grand_map(), pedal, options)` |
| Double bass, recorded | `double_bass_map()`, C1 to A3, pedal `[]` |
| Orchestra, recorded | `violins_map violas_map cellos_map flute_map clarinet_map trumpet_map horn_map trombone_map timpani_map`, pedal `[]`, `part.gate = 1.0`. `'` plays real short strokes, `pizz` real plucked strings |
| Harp, organ, guitars, recorded | `harp_map organ_map organ_pedal_map electric_guitar_map bass_guitar_map`, pedal `[]`. Write the bass as it sounds |
| Men's choir, recorded | `mens_choir_map()`, D2 to E4, sings "ah". One singer: pass `ensemble(notes, 4, seed)` instead of `humanize` to get a group |
| Choirs on other vowels | `mens_choir_on(SungVowel.Oo)`, `womens_choir_on(SungVowel.Ah)`, G3 to E5: `Ah Oh Oo Eh Ee`. Reshaped from the one recorded man, so let a person judge them |
| Jazz drums, recorded | `jazz_kit_map()` with a part written by `part.drum` |
| Piano, modelled | `Piano { bright, hammer, sustain, pedal }` |
| Guitar, harp, bass strings | `PluckedString { damping, bright, pick_pos }` |
| Bells, wood, glass | `Mallet { material, bright }` |
| Voices | `Choir { vowel, attack_ms, release_ms }` |
| Synth | `mix.play_synth("bass", notes, patch_bass(), options)`, also `patch_pad`, `patch_pluck`, `patch_lead`, `patch_supersaw` |
| Drums, modelled | `part.drum(form, span, Drum.Snare, "....x.......x...")`, then `DrumKit { tune, ring, wires, bright }` |
| Electronic drums | `mix.score(groove, key)`, then `score.drums(...)` and `mix.insert_score` |
| Sound effects | `mix.track()`, then `tap`, `chime`, `sweep`, and `mix.insert_track` |
| Your own | Implement `Instrument`; see [references/instruments.md](references/instruments.md) |

## Effects and mixing

Every bus takes `BusOptions { fx: Fx { ... } }`. The order is fixed, whatever order you write them in:

| Field | Use |
|---|---|
| `high_pass_hz` `low_pass_hz` | Cut rumble or treble |
| `equalizer: Equalizer { low_db, body_db, presence_db, air_db }` | Four bands, each with its `_hz`. Cut before you boost |
| `deess_db` | Hissing consonants; `6` for a voice |
| `compressor: .Some(Compressor { threshold_db, ratio, attack_ms, release_ms, makeup_db, mix })` | Evens out loud and quiet |
| `drive` | Warm tape |
| `amp: .Some(Amp { gain, tone, speaker })` | Guitar amplifier, from barely dirty to a wall. Keeps the loudness |
| `lofi` `chorus` `phaser` `flanger` with `sweep_hz` | Character, `0..1` |
| `delay_ms` `delay_mix`, `reverb_mix` `reverb_s` | Echo and hall |

After the buses are in the mix:

```blood
mix.automate("pad", Knob.LowPass, [Turn { at_ns: 0, to: 300.0 }, Turn { at_ns: form.start_ns(chorus), to: 16_000.0 }])?
mix.group("strings", ["violins", "cellos"], BusOptions { fx: Fx { compressor: .Some(Compressor {}) } })?
mix.in_room("strings", "recordings/church.wav", 0.3)?   // an impulse response of your own
```

Knobs are `Gain` (dB), `LowPass`, `HighPass` (Hz), `Echo(ms)` and `Hall(seconds)` (share, `0..1`). Groups can hold groups, and `--only` takes their names.

## Why a mix sounds flat

Recorded basses and drum overheads hold almost nothing below 60 Hz. For rock, pop and anything with a band, put a floor under them:

```blood
mix.play("low end", bass.notes.view_of(), LowEnd { kicks: kit.hits(Drum.Kick) }, BusOptions { place: .Some(Place { angle: 0.0, spread: 0.0, lfe: 1.0 }) })
```

`Target` decides how the master is finished: `lufs` (about `-11` for rock, `-14` for a band, `-16` for orchestra and piano), `density` (`0.3`; `0.45` for loud pieces, more squashes the sections together) and `balance` (`0.5`; `0` keeps the sum's own tone). Watch `LRA`: when it falls under 3, the quiet parts are gone.

## Recordings of the person

`./scripts/bloodsound add <audio file> [NAME]` copies any audio file to `recordings/NAME.wav`, which stays out of Git. Play it with `mix.play_takes("voice", [Take { ... }], options)?`:

| Field | Use |
|---|---|
| `file`, `at_ns`, `from_s`, `to_s` | Which part of the file, and where it starts in the piece |
| `fade_in_ms`, `fade_out_ms`, `gain_db` | Edges and level |
| `shift`, `stretch`, `lasts_ns` | Pitch without length, length without pitch, or an exact length |
| `material: Material.Voice` | One voice at a time: shifts sound like the same person. Needed for the next two |
| `throat` | Semitones: smaller person up, bigger person down, same pitch |
| `tuning: .Some(Tuning.to_notes("D E F# G A B C#")?)` | Pulls onto notes; `strength`, and `glide_ms` `0` for the hard effect |
| `denoise_db` | Steady noise, learnt from the pauses; `12` to start |

Only edit a voice with its owner's consent, and do not present a changed voice as a real statement of that person.

## When something is wrong

| Symptom | Fix |
|---|---|
| `chopped_end` | Add a ring-out bar with `r:` in every part |
| `dead_air` | Shorten the ending or let a note hold through the gap |
| `masked_bus` or `silent_bus` | Raise its `gain_db`, or lower what covers it |
| Muddy low end | Keep chords above C3; `Fx { high_pass_hz: .Some(160.0) }` on pads |
| Mechanical | Different dynamics per phrase, a ramp into the last bar, then `humanize` |
| Sounds electric | Use the recorded maps; the models are a fallback |
| Recorded drums too quiet | They keep their natural level: start at `gain_db: 9.0` |
| Harsh or dull modelled piano | `bright` down or up in steps of 0.15 |
| One hand hides the other | `--only right` and `--only left` to compare, then change `gain_db` |

## Try before you edit

```sh
./scripts/bloodsound params star_spangled_banner
./scripts/bloodsound render star_spangled_banner slow.mp3 --set bpm=72 --set bright=0.3
./scripts/bloodsound render star_spangled_banner last.wav --section Banner
```

Two versions to choose from? The louder one always seems better, so compare them at equal loudness:

```sh
./scripts/bloodsound compare star_spangled_banner --set bright=0.3 --vs --set bright=0.7
```

It names the differences and writes both in turns, six seconds each, for a person to hear.

## Score

```sh
./scripts/bloodsound score star_spangled_banner banner.musicxml   # or .mid
```

MusicXML holds the written values, MIDI the performance with its tempo changes and humanized times. Slurs, hairpins, pizzicato and half pedals are not in the MusicXML.

## Surround

```sh
./scripts/bloodsound render round_the_room out.flac --surround --verify   # 5.1; also .m4a .ac3 .eac3 .wav
```

Place a bus with `BusOptions { place: .Some(Place { angle: 110.0, spread: 8.0 }) }`. Angles run clockwise: `-30` and `30` are the front speakers, `0` the centre, `110` and `-110` the rear ones. `lfe` sends the lowest octaves to the subwoofer. Keep `pan` as well, because the stereo mix uses it. Move a bus with `mix.travel("harp", [Waypoint { at_ns, angle: 0.0 }, Waypoint { at_ns, angle: 360.0 }])`; angles may exceed 360 for further turns. The 5.1 mix moves around the listener; the stereo mix moves left and right and gets a little softer behind.

`--headphones` instead of `--surround` uses the same places for two ears. It is for headphones only.

Bluetooth and AirPlay carry stereo only; soundbars on HDMI ARC want `.ac3`.

## Video

```sh
./scripts/bloodsound cover round_the_room still.png --wide --at 12     # look at a moment first, without ffmpeg
./scripts/bloodsound video round_the_room round.mp4 --artist "Name"     # 5.1; --stereo for phones and the web
```

Bus names appear as captions, so name buses after their instruments. Use `--artist` only with a name the person gave you.
