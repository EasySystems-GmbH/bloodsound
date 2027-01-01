# Writing parts and patterns

## Parts

One `Part` is one hand or one voice. Write it in phrases and let each call name its first bar:

```blood
right.write(form, 0, "mf F4:e. D4:s")?                      // pickup
right.write(form, 1, "Bb3:q D4:q F4:q | Bb4:h D5:e. C5:s")?
```

- Every call starts at `mf`. Begin each phrase with its own dynamic.
- `part.gate` is the sounding share of a note's length: `0.95` by default, lower for a detached touch.
- `part.transpose(-2.0)` moves everything written so far by semitones.
- Two voices with different rhythms in one hand are two parts. Play them on two buses or append the notes of one to the other.
- Avoid the same key in both hands at once. A real piano cannot do it and it gets louder than you expect.

Check with `./scripts/bloodsound notes <piece>`. Humanized starts can read as beat 1.99 instead of 2.

## Drums

```blood
let kit = bloodsound.Part.new()
kit.drum(form, chorus, bloodsound.Drum.Ride, "x..x.xx..x.x")?
kit.drum(form, chorus, bloodsound.Drum.Snare, "...x.....X.. | ...x.o...X.o")?
```

One string is one bar and its length is the grid: 16 characters in 4/4 are sixteenths, 8 are eighths, 12 are swung triplets. `x` hits, `X` accents, `o` is a ghost note. Bars separated by `|` repeat over the span. Write a fill by calling `drum` again for just that bar. Hits follow ramps and holds.

Pieces of the kit: `Kick Snare Rim ClosedHat PedalHat OpenHat Ride Crash LowTom HighTom`. A hat stroke stops a ringing open hat.

## Lines

`Line` is for patterns on a sixteenth grid with swing:

```blood
let bass = bloodsound.Line.new(groove, key)
bass.arpeggio(form.all(), chords.view_of(), 1u32, "1~.1..1~..1.5~8.", bloodsound.LaneOptions { octave: 2 })?
```

Digits are scale degrees (or chord degrees in `arpeggio`), `~` holds and `.` rests. A pattern longer than one bar runs across the bar line. `progression("1 6 3 7")` names chord roots; `Line.chords` sustains them.

Lines do not follow `ramp` or `hold`. Use parts for music that breathes.

## Loops

Use `PieceKind.Loop` and `Mix.looped(form.duration_ns(), tail_ns)`. Reverb and releases past the end wrap onto the start. `verify` measures the seam.
