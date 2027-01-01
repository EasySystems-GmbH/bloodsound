# Building an instrument

An instrument turns notes into a stereo buffer:

```blood
pub trait Instrument {
    fn play(i: Self, notes: [Note], dur_ns: u64, seed: u64) -> audio.Buffer
}
```

Each `Note` has `at_ns`, `dur_ns`, `midi` (fractional, 69.0 is A4) and `vel` from 0 to 1. Return 48 kHz stereo exactly `dur_ns` long. [music_box.blood](../../../src/examples/studies/music_box.blood) is a complete example.

- Start every note over at least 0.8 ms, or it clicks. `verify` reports clicks.
- Let velocity change the tone, not only the level. Louder notes are brighter on nearly every real instrument.
- Skip partials above about 16 kHz so they do not alias.
- Draw randomness from `seed` with `audio.hash_event_seed` and `audio.rng_bipolar`.
- Leave reverb and loudness to `BusOptions` and the master.
- Put it in the piece first. Move it to `src/music/` when a second piece needs it, and add a tuning test there.

Useful parts in `pkg/audio`: `CytomicSvf` (filters), `AnalogPolySynth`, `HouseholderFdnReverb`. Search with `./scripts/bloodsound catalog <words>`.

## Adding recordings

Write a `SampleMap` beside the ones in [sampler.blood](../../../src/music/sampler.blood). Zones cover key ranges and name the recorded key (`root`). Layers run from quiet to loud, and each lists its takes. Set `one_shot` for drums and `choke` for keys that stop each other. Files may be FLAC at 48 kHz or WAV.

Check the octave: recordings label C4 as 60 here, but some packs call it C3. Play one note, then read its pitch in `picture`.

For instruments that hold a tone, set `sustained`, `attack_s` and `release_s`, as in [orchestra.blood](../../../src/music/orchestra.blood).

## Credit

Music made with `grand_map()` needs a credit for the Salamander Grand Piano (CC BY 3.0). For a jingle or an advertisement, use the other packs, which are CC0, or computed instruments.
