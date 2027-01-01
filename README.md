# bloodsound

A code-first music and sound studio written in [Blood](https://github.com/anomalyco/blood), built so an agent can compose, check and deliver audio. It is the audio sibling of [bloodshot](https://github.com/anomalyco/bloodshot).

A piece is one source file. You write the notes, the timing and the instruments; the same file and parameters always produce the same samples. Acoustic instruments play from recordings, synthesizers and effects are computed, and there is no generative model.

[![A frame from the film of In the Hall of the Mountain King: five glowing speakers around the listener, and every note as a light](docs/images/film.jpg)](https://github.com/EasySystems-GmbH/bloodsound/releases/download/v0.1.1/mountain_king.mp4)

*In the Hall of the Mountain King* (Grieg, 1875), written as code: [watch](https://github.com/EasySystems-GmbH/bloodsound/releases/download/v0.1.1/mountain_king.mp4) or [listen](https://github.com/EasySystems-GmbH/bloodsound/releases/download/v0.1.1/mountain_king.mp3).

## Start

```sh
./scripts/bloodsound setup
./scripts/bloodsound samples starter  # a recorded grand piano, 190 MB
./scripts/bloodsound play star_spangled_banner
./scripts/bloodsound samples all      # full piano, drums, orchestra, guitars and voice, about 2.1 GB
./scripts/bloodsound render happy_birthday birthday.mp3
./scripts/bloodsound video round_the_room round.mp4 --artist "Your name"
```

Without the recordings, add `--set sound=modelled` to hear the built-in models. Setup needs about 15 seconds on macOS (Apple silicon), Linux or Windows (in Git Bash). See [docs/setup.md](docs/setup.md).

## What a piece looks like

```blood
let form = bloodsound.Form.meter(104.0, 3u32)      // tempo, beats per bar
form.pickup_beats = 1.0                            // the upbeat is bar 0
let _ = form.push("Verse", 8u32)
form.hold(6u32, 2.0, 0.6)                          // linger on bar 6, beat 2

let right = bloodsound.Part.new()
right.write(form, 0, "mf C4:e. C4:s | D4:q C4:q F4:q | E4:h r:q | ...")?

mix.play_recorded("right", right.notes.view_of(), bloodsound.grand_map(), [], bloodsound.BusOptions {})
```

Drums are patterns: `kit.drum(form, chorus, bloodsound.Drum.Ride, "x..x.xx..x.x")?`.

Already have the notes? `./scripts/bloodsound import song.mid my_song` turns a MIDI, MusicXML or `.mxl` file into such a source file, ready to edit.

The way back works too: `score my_song song.musicxml` writes the notes for MuseScore, Dorico or Sibelius, and `song.mid` for a sequencer.

Swap the recorded grand for `double_bass_map()` or `jazz_kit_map()`, or use `mix.play` with a computed instrument: `Piano`, `PluckedString`, `Mallet`, `Choir`, `Synth` or your own. [music_box.blood](src/examples/studies/music_box.blood) defines one in about 25 lines.

## Pieces

| Piece | What it shows |
|---|---|
| [schon_immer](src/examples/flagship/schon_immer.blood) | An original that grows from one chord sequence on the piano to orchestra, band and choir, with a harp that circles the listener |
| [star_spangled_banner](src/examples/flagship/star_spangled_banner.blood) | Recorded grand piano, four phrases, fermata and ritardando |
| [happy_birthday](src/examples/flagship/happy_birthday.blood) | Recorded grand piano, the shortest complete arrangement |
| [star_spangled_orchestra](src/examples/flagship/star_spangled_orchestra.blood) | The anthem for ten orchestra parts, from solo horn to tutti |
| [easymedia_jingle](src/examples/flagship/easymedia_jingle.blood) | Seven-second sound logo on the notes E A E D A, `--set style=lounge` or `modern` |
| [two_pianos](src/examples/flagship/two_pianos.blood) | A conversation between two pianos, far left and far right |
| [round_the_room](src/examples/flagship/round_the_room.blood) | Frère Jacques as a round from four corners, made for 5.1 |
| [mountain_king](src/examples/flagship/mountain_king.blood) | Grieg for 5.1: the theme sneaks in, then races around the listener |
| [speaker_check](src/examples/sfx/speaker_check.blood) | Names every 5.1 speaker by its number of strokes |
| [when_the_saints](src/examples/flagship/when_the_saints.blood) | Recorded swing trio: grand piano, walking bass and a drum kit with fills |
| [music_box](src/examples/studies/music_box.blood) | An instrument built inside the piece |
| [night_loop](src/examples/studies/night_loop.blood) | Drums, bass, pad and pluck in a seamless loop |
| [rising_sun](src/examples/flagship/rising_sun.blood) | House of the Rising Sun as a rock ballad: two distorted guitars, a solo, organ, bass, drums and choir |
| [night_drive](src/examples/flagship/night_drive.blood) | Original synthwave, with chords that breathe with the bass drum |
| [loose_gravel](src/examples/flagship/loose_gravel.blood) | Original hard rock: a dry riff, two crunchy guitars, straight drums and a solo |
| [voice_lab](src/examples/studies/voice_lab.blood) | One recorded voice, tuned, shifted, stretched, amplified, turned into a chord and put in a real room |
| [vowels](src/examples/studies/vowels.blood) | Women's and men's choir on five vowels, in 7/8 |
| [coin](src/examples/sfx/coin.blood) | A one-shot sound effect |

## The loop

An agent cannot listen, so the studio gives it five things to read:

- `verify` measures loudness, peaks, clicks, silence, balance and the ending, names a fix for each problem and finishes with `CLEAN` or `NOT CLEAN`.
- `notes` prints every written note with its bar, beat, pitch and velocity.
- `picture` draws the waveform, spectrogram, piano roll and bus activity.
- `params` and `--set` change tempo, tone or harmony without editing the source.
- `compare` renders two versions, brings them to the same loudness, names the differences and writes both in turns, so a person can judge them fairly.

These find technical faults and wrong notes. Whether a piece is good still needs a person's ears.

## Video and covers

`video` films a piece in 1080p with 5.1 sound: every written note is a light at the place in the room where it sounds, and the five speakers glow with their real level. `--stereo` writes stereo AAC for phones and the web, `--headphones` the mix described below. `cover` draws a square picture of the fullest moment with the title, `--wide` a 16:9 one. Both are computed from the notes and the sound; there is no stock material and no font file.

## Your own recordings

```sh
./scripts/bloodsound add interview.m4a          # becomes recordings/interview.wav, which Git ignores
```

```blood
mix.play_takes("voice", [bloodsound.Take {
    file: "recordings/interview.wav", from_s: 2.5, to_s: 14.0, at_ns: form.at_ns(5u32, 1.0)
    material: bloodsound.Material.Voice, denoise_db: 12.0, tuning: .Some(bloodsound.Tuning {})
}], bloodsound.BusOptions { fx: bloodsound.Fx { deess_db: 6.0, compressor: .Some(bloodsound.Compressor {}) } })?
```

A take can be cut, faded, cleaned of steady noise, tuned, shifted, stretched without changing its pitch and given a bigger or smaller throat. Every bus has an equalizer, a compressor, a guitar amplifier, lo-fi, phaser, flanger, chorus, echo and hall. Controls move over time with `automate`, buses share effects with `group`, and `in_room` adds a real place from an impulse response.

## Headphones

On headphones each ear hears only its own channel, so music sits inside the head. `render <piece> out.mp3 --headphones` computes what both ears would hear in the room instead: the far ear gets every instrument a little later and darker, and the walls answer. Use it for headphones only; speakers want the normal stereo or the 5.1 mix.

## Where to go next

- [AGENTS.md](AGENTS.md): rules for working in this repository
- [skills/bloodsound/SKILL.md](skills/bloodsound/SKILL.md): how to compose with it
- [ARCHITECTURE.md](ARCHITECTURE.md): how it is put together
- [CONTRIBUTING.md](CONTRIBUTING.md): how to take part, and which music is allowed
- [CHANGELOG.md](CHANGELOG.md): what changed

## License

The studio is under the [MIT license](LICENSE), © 2027 EasyCompany Holding AG. Three original pieces, *Schon immer*, *Two Pianos* and the *EasyMedia Jingle*, are not: all rights reserved, see [LICENSE-PIECES.md](LICENSE-PIECES.md). Recorded instruments are downloaded separately and keep their own licenses, see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
