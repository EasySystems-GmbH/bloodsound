# bloodsound

A code-first music and sound studio written in [Blood](https://github.com/anomalyco/blood), built so an agent can compose, check and deliver audio. It is the audio sibling of [bloodshot](https://github.com/anomalyco/bloodshot).

A piece is one source file. You write the notes, the timing and the instruments; the same file and parameters always produce the same samples. There are no sample libraries and no generative model.

## Start

```sh
./scripts/bloodsound setup
./scripts/bloodsound play star_spangled_banner
./scripts/bloodsound render happy_birthday birthday.mp3
```

Setup needs about 15 seconds on macOS (Apple silicon) or Linux. See [docs/setup.md](docs/setup.md).

## What a piece looks like

```blood
let form = bloodsound.Form.meter(104.0, 3u32)      // tempo, beats per bar
form.pickup_beats = 1.0                            // the upbeat is bar 0
let _ = form.push("Verse", 8u32)
form.hold(6u32, 2.0, 0.6)                          // linger on bar 6, beat 2

let right = bloodsound.Part.new()
right.write(form, 0, "mf C4:e. C4:s | D4:q C4:q F4:q | E4:h r:q | ...")?

mix.play("right", right.notes.view_of(), bloodsound.Piano { bright: 0.6 }, bloodsound.BusOptions {})
```

Drums are patterns: `kit.drum(form, chorus, bloodsound.Drum.Ride, "x..x.xx..x.x")?`.

Swap `Piano` for `PluckedString`, `Mallet`, `Choir`, `Synth` or an instrument of your own. [music_box.blood](src/examples/studies/music_box.blood) defines one in about 25 lines.

## Pieces

| Piece | What it shows |
|---|---|
| [star_spangled_banner](src/examples/flagship/star_spangled_banner.blood) | Solo piano, four phrases, fermata and ritardando |
| [happy_birthday](src/examples/flagship/happy_birthday.blood) | Solo piano, the shortest complete arrangement |
| [when_the_saints](src/examples/flagship/when_the_saints.blood) | Swing trio: grand piano, walking bass and a drum kit with fills |
| [music_box](src/examples/studies/music_box.blood) | An instrument built inside the piece |
| [night_loop](src/examples/studies/night_loop.blood) | Drums, bass, pad and pluck in a seamless loop |
| [coin](src/examples/sfx/coin.blood) | A one-shot sound effect |

## The loop

An agent cannot listen, so the studio gives it four things to read:

- `verify` measures loudness, peaks, clicks, silence, balance and the ending, names a fix for each problem and finishes with `CLEAN` or `NOT CLEAN`.
- `notes` prints every written note with its bar, beat, pitch and velocity.
- `picture` draws the waveform, spectrogram, piano roll and bus activity.
- `params` and `--set` change tempo, tone or harmony without editing the source.

These find technical faults and wrong notes. Whether a piece is good still needs a person's ears.

## Where to go next

- [AGENTS.md](AGENTS.md): rules for working in this repository
- [skills/bloodsound/SKILL.md](skills/bloodsound/SKILL.md): how to compose with it
- [ARCHITECTURE.md](ARCHITECTURE.md): how it is put together
