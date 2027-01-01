# Changelog

## Unreleased

- Time signatures such as 7/8 and changes between them, in pieces and in `import`
- `import` keeps the sustain pedal, grace notes, MusicXML drums, and plays repeats, endings, da capo and dal segno
- `score` writes a piece as MusicXML or MIDI
- `--headphones` renders every instrument around the head, also for `video`
- `compare` puts two versions at the same loudness and names the differences
- The recorded piano has key, damper and pedal noises and open strings that ring along; `*half` and `*up` in the notation. Piano pieces sound slightly different from 0.1.1
- Women's choir, and both choirs on five vowels
- Own recordings: `add`, `play_takes`, cutting, fades, noise reduction, pitch correction, pitch, length and throat
- Equalizer, compressor, de-esser, guitar amplifier, lo-fi, phaser and flanger on every bus
- Masters come closer to released music: tonal balance, rounded peaks and a `LowEnd` under bass and drums. Every piece sounds different from before, and most are louder
- `automate` moves level, filters, echo and hall over time; `group` mixes buses together; `in_room` adds a real room
- New pieces: House of the Rising Sun as rock, Night Drive, Loose Gravel, Voice Lab and Vowels
- A `starter` pack with a recorded piano in 190 MB
- Windows, in Git Bash
- `Part.pedal_ns` is now `Part.pedal`, and the instruments take the same marks

## 0.1.1 (2027-01-01)

First public version. It replaces 0.1.0, which named the wrong copyright holder; the code is the same.

- Written notation checked bar by bar, tempo ramps, fermatas, slurs, hairpins, triplets and ties
- Recorded piano, drums, double bass, orchestra, harp, organ, guitars and men's choir; computed models as a fallback
- Synthesizers, drum patterns, effects and sound design
- Stereo and 5.1 masters, with instruments that can move around the listener
- `verify`, `notes`, `picture` and `params`, so an agent can check a piece without hearing it
- `video` and `cover`, drawn from the notes and the sound
- `import` for MIDI, MusicXML and `.mxl`
- Thirteen pieces
