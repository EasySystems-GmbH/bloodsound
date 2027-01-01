# Working in bloodsound

Read [skills/bloodsound/SKILL.md](skills/bloodsound/SKILL.md) before composing and [ARCHITECTURE.md](ARCHITECTURE.md) before changing the engine.

## The loop

1. `./scripts/bloodsound catalog <words>` before writing a helper, instrument or effect. It may exist.
2. Write or change the piece.
3. `./scripts/bloodsound verify <piece>` until it prints `CLEAN`.
4. `./scripts/bloodsound notes <piece>` and compare the melody with its source, bar by bar.
5. `./scripts/bloodsound picture <piece>` and look at the image.
6. Before you commit: `./scripts/bloodsound check`.

`CLEAN` means no technical fault was measured. It says nothing about taste. Report what you measured and what you looked at, and say that nobody has listened if nobody has.

## Rules

- **Blood only.** The studio, its tools and the pieces are written in Blood. Shell is for the wrapper and the installer.
- **A piece is a pure value.** No clock, no network, no unseeded randomness. The same source and parameters give the same samples.
- **Record the acoustic, compute the electronic.** Piano, bass, strings and drums play from recordings when a pack exists. Models are the fallback for machines without the packs.
- **Check a pack's license before adding it.** Only CC0, public domain or CC BY. Pin the commit in `scripts/install-samples.sh` and credit it in `THIRD-PARTY-NOTICES.md`.
- **Silence is the default.** Do not add hiss, drones or beds to fill space.
- **Master once.** `Piece.bounce` does it. Buses stay unmastered; set balance with `gain_db`.
- **Errors, not guesses.** A bar with the wrong number of beats or an unknown character fails and names the bar. Never pad it silently.
- **Respect the batches.** `core < music < verify < host < cli and examples`. `./scripts/bloodsound dag` checks it.
- **This repository is public.** Apart from copyright lines and credits, no names of private people, addresses, hosts, keys, local paths or personal media, and nothing that only works on one person's network. Names for a film or cover come from `--artist`. Recordings, photos and renders stay out of Git.
- **Document the contract.** Public declarations carry a `///` line; `catalog` searches it.
- Keep files under 750 lines. Avoid names ending in `Manager`, `Helper`, `Util`, `Info`, `Opts` or `Cfg`.
- `pkg/` is a pinned copy of upstream. Never edit it.

## Music you may add

Only public-domain or original music. Name the composer and year in the file's first line. A modern arrangement or recording of an old tune can still be protected, so write your own arrangement from the melody. Do not put lyrics in the repository.

`schon_immer`, `two_pianos` and `easymedia_jingle` are protected works, not MIT ([LICENSE-PIECES.md](LICENSE-PIECES.md)). Keep their copyright line, and do not copy their music into other pieces, templates, docs or releases.

## Adding things

- **A piece:** `./scripts/bloodsound new <name>`.
- **An instrument:** implement `Instrument` in `src/music/`, or in the piece if only that piece uses it. Test its tuning and that it is deterministic.
- **A verifier rule:** add it to `src/verify/verdict.blood` with a concrete fix in the message and a test that triggers it.
