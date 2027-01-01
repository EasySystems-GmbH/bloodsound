# Setup

```sh
./scripts/bloodsound setup
```

This downloads the Blood release pinned in `scripts/BLOOD_SHA`, checks its SHA-256 and places it in `.toolchain/`. The `audio` and `image` packages from the same commit go into `pkg/`. Both folders are ignored by Git. Running it again does nothing once they are in place.

| Platform | Status |
|---|---|
| macOS, Apple silicon | Supported |
| Linux, x86-64 and arm64 | Supported by the installer; checked in CI on x86-64 |
| Windows, x86-64 | In Git Bash, which comes with Git for Windows; checked in CI. WSL works too |
| macOS on Intel | No pinned toolchain |

## Recorded instruments

```sh
./scripts/bloodsound samples                # list packs and sizes
./scripts/bloodsound samples starter        # the grand piano with 4 of its 16 loudnesses, 190 MB
./scripts/bloodsound samples salamander     # grand piano, 715 MB
./scripts/bloodsound samples orchestra      # strings, brass, woodwinds and timpani, 410 MB
./scripts/bloodsound samples all            # everything, about 2.1 GB
```

Each pack is a pinned Git commit, so Git checks every file. They go to `assets/instruments/`, which Git ignores; delete a folder there to free the space. Installing needs up to twice the size of a pack for a moment. Licenses are in [THIRD-PARTY-NOTICES.md](../THIRD-PARTY-NOTICES.md).

`starter` is enough for the piano pieces. Once `salamander` is there, it is used instead and `starter` can be deleted.

Pieces that use recordings exit with code 3 when a pack is missing. `check` then tests their modelled version instead, which is what CI does.

## Optional tools

- `unzip` opens `.mxl` scores for `import`.
- `ffmpeg` writes `.mp3`, `.m4a`, `.flac`, `.ac3`, `.eac3` and, with libx264, the `video` files. WAV and covers need nothing.
- `afplay` (part of macOS) or `ffplay` plays a piece with `./scripts/bloodsound play`.

To move to a newer Blood, change `scripts/BLOOD_SHA` together with the version and checksums at the top of `scripts/install-toolchain.sh`, run setup and then `./scripts/bloodsound check`.
