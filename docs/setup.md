# Setup

```sh
./scripts/bloodsound setup
```

This downloads the Blood release pinned in `scripts/BLOOD_SHA`, checks its SHA-256 and places it in `.toolchain/`. The `audio` and `image` packages from the same commit go into `pkg/`. Both folders are ignored by Git. Running it again does nothing once they are in place.

| Platform | Status |
|---|---|
| macOS, Apple silicon | Supported |
| Linux, x86-64 and arm64 | Supported by the installer; checked in CI on x86-64 |
| macOS on Intel, Windows | No pinned toolchain. On Windows use WSL |

Optional tools:

- `ffmpeg` writes `.mp3`, `.m4a` and `.flac`. WAV needs nothing.
- `afplay` (part of macOS) or `ffplay` plays a piece with `./scripts/bloodsound play`.

To move to a newer Blood, change `scripts/BLOOD_SHA` together with the version and checksums at the top of `scripts/install-toolchain.sh`, run setup and then `./scripts/bloodsound check`.
