#!/usr/bin/env bash
# Install the pinned Blood compiler, standard library and workspace packages from
# anomalyco/blood GitHub Releases. Adapted from anomalyco/bloodshot (MIT, see
# THIRD-PARTY-NOTICES.md), reduced to the three packages bloodsound uses.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VER="0.0.30"
BLOOD_SHA="$(tr -d '[:space:]' < "$ROOT/scripts/BLOOD_SHA")"
EXPECTED_SRC_SHA256="39f95ef60700209a4df1aeeafbdec9ff245df5aa92a552646ff920bee9222ed2"
REV="${VER}-${BLOOD_SHA:0:9}"
REPO="anomalyco/blood"
DEST="$ROOT/.toolchain/blood-${REV}"
TOP_DIRS=(audio image)
MEMBERS=(pkg/audio pkg/audio/sfx pkg/image)

ARCHIVE=tar.gz
STD_STORE=bin/std-store
case "$(uname -sm)" in
  "Darwin arm64")
    HOST=macos-arm64
    EXPECTED_SHA256="302e8fa1c7cdf15822870f8c4577eb7fd1f4796f06beedba6f545f2ac55007ed" ;;
  "Linux x86_64")
    HOST=linux-x86_64
    EXPECTED_SHA256="634709a5df3dcea0b6922ad6d48c426cfe92987f1457c4a13e678ab4915cf1ab" ;;
  "Linux aarch64")
    HOST=linux-arm64
    EXPECTED_SHA256="db755c912a1de54152ba1cb7bebcc0cf7266356416df4f29e650df3bae96a387" ;;
  MINGW*x86_64|MSYS*x86_64)
    # Git Bash on Windows.
    HOST=windows-x86_64
    ARCHIVE=zip
    STD_STORE=share/blood/std-store
    EXPECTED_SHA256="cd2afe5aeeb4a63d72cf7800b27bb349a99b069ddbae7592852778dbf9fddbec" ;;
  *)
    echo "install-toolchain.sh: no toolchain for $(uname -sm); see docs/setup.md" >&2
    exit 1 ;;
esac

has_packages() {
  local member
  for member in "${MEMBERS[@]}"; do
    [[ -s "$1/$member/package.blood" ]] || return 1
  done
}

ready() {
  [[ -x "$DEST/bin/blood" && -s "$DEST/$STD_STORE/sysroot.k2" ]] &&
    [[ -f "$DEST/.sha256" && "$(< "$DEST/.sha256")" == "$EXPECTED_SHA256" ]] && has_packages "$DEST"
}

sha=(shasum -a 256)
if command -v sha256sum >/dev/null; then sha=(sha256sum); fi
verify_sha() {
  printf '%s  %s\n' "$1" "$2" | "${sha[@]}" -c - >/dev/null || {
    echo "install-toolchain.sh: SHA-256 verification failed for ${2##*/}" >&2
    exit 1
  }
}

mkdir -p "$ROOT/.toolchain"
# Windows has no such permissions; there the folder keeps those of the checkout.
private=(-m 700)
if [[ "$HOST" == windows-* ]]; then private=(); else chmod go-w "$ROOT/.toolchain"; fi
STAGE="$ROOT/.toolchain/.install-${REV}"
if ! mkdir ${private[@]+"${private[@]}"} "$STAGE"; then
  echo "install-toolchain.sh: check for another setup before removing $STAGE" >&2
  exit 1
fi
trap 'rm -rf "$STAGE"' EXIT

if ! ready; then
  name="blood-${VER}-${HOST}.${ARCHIVE}"
  echo "Downloading $name from $REPO..." >&2
  curl -fsSL --proto '=https' --tlsv1.2 -o "$STAGE/$name" \
    "https://github.com/$REPO/releases/download/v${VER}/$name"
  verify_sha "$EXPECTED_SHA256" "$STAGE/$name"
  mkdir -p "$STAGE/toolchain/bin" "$STAGE/src"
  if [[ "$ARCHIVE" == zip ]]; then
    # Git Bash has no unzip; the tar that comes with Windows reads zip files.
    "$(cygpath -u "$SYSTEMROOT")/System32/tar.exe" -xf "$(cygpath -w "$STAGE/$name")" -C "$(cygpath -w "$STAGE/toolchain")"
  else
    tar -xzf "$STAGE/$name" -C "$STAGE/toolchain/bin"
    chmod +x "$STAGE/toolchain/bin/blood"
  fi
  [[ "$HOST" == windows-* ]] || chmod go-w "$STAGE/toolchain" "$STAGE/toolchain/bin"

  echo "Downloading pinned packages (${BLOOD_SHA:0:9})..." >&2
  curl -fsSL --proto '=https' --tlsv1.2 -o "$STAGE/src.tar.gz" \
    "https://github.com/$REPO/archive/${BLOOD_SHA}.tar.gz"
  verify_sha "$EXPECTED_SRC_SHA256" "$STAGE/src.tar.gz"
  paths=()
  for d in "${TOP_DIRS[@]}"; do paths+=("blood-${BLOOD_SHA}/pkg/$d"); done
  tar -xzf "$STAGE/src.tar.gz" -C "$STAGE/src" "${paths[@]}"
  mv "$STAGE/src/blood-${BLOOD_SHA}/pkg" "$STAGE/toolchain/pkg"

  # Upstream tests and the C ABI shim need packages this workspace does not carry.
  find "$STAGE/toolchain/pkg" -type d -name tests -prune -exec rm -rf {} +
  find "$STAGE/toolchain/pkg" -type f -name '*_tests.blood' -exec rm -f {} +
  rm -rf "$STAGE/toolchain/pkg/image/cabi"
  for member in "${MEMBERS[@]}"; do
    m="$STAGE/toolchain/$member/package.blood"
    awk '
      {
        t = $0; sub(/^[[:space:]]+/, "", t)
        if (index(t, "Batch { name: \"tests\"") == 1) next
        if (index(t, "test_deps:") == 1) next
        line = $0
        gsub(/"[^"]*_tests\.blood",?[[:space:]]*/, "", line)
        gsub(/,[[:space:]]*\]/, "]", line)
        gsub(/,[[:space:]]*exclude:[[:space:]]*\[[[:space:]]*\]/, "", line)
        print line
      }
    ' "$m" > "$m.tmp"
    mv -f "$m.tmp" "$m"
  done
  echo "$EXPECTED_SHA256" > "$STAGE/toolchain/.sha256"
  rm -rf "$DEST"
  mv "$STAGE/toolchain" "$DEST"
  ready || { echo "install-toolchain.sh: incomplete toolchain archive" >&2; exit 1; }
fi

if [[ ! -e "$ROOT/pkg" ]]; then
  cp -R "$DEST/pkg" "$STAGE/pkg"
  mv "$STAGE/pkg" "$ROOT/pkg"
elif ! has_packages "$ROOT"; then
  echo "install-toolchain.sh: existing pkg/ is incomplete. Move it aside and rerun setup." >&2
  exit 1
fi
echo "Blood $REV ready ($HOST)." >&2
