#!/usr/bin/env bash
# Download recorded instruments into assets/instruments/, which Git ignores. Each pack is a pinned
# commit, and Git checks every file against its hash. Licenses: THIRD-PARTY-NOTICES.md.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$ROOT/assets/instruments"

# `starter` holds the piano of `salamander` with four loudnesses instead of sixteen; `all` leaves it out.
# name | GitHub repository | commit | size | paths to fetch
PACKS=(
  "starter|sfzinstruments/SalamanderGrandPiano|3382bf9496bba2486f5ab0de55a264d1dfc38404|190 MB|/Samples/*v3.flac /Samples/*v6.flac /Samples/*v10.flac /Samples/*v14.flac /Samples/rel* /Samples/harmL* /Samples/harmS* /Samples/pedal* /LICENSE /README.md"
  "salamander|sfzinstruments/SalamanderGrandPiano|3382bf9496bba2486f5ab0de55a264d1dfc38404|715 MB|/Samples/ /LICENSE /README.md"
  "virtuosity|sfzinstruments/virtuosity_drums|9f04cf9a734527edfbb0a4eee1f674e45bbf71bc|175 MB|/Samples/oh/ !/Samples/oh/snareoff/ !/Samples/oh/flatride/ /LICENSE /README.md"
  "doublebass|sfzinstruments/dsmolken.double-bass|c2985eb647109d2a8f30a70071e3e163339d7396|116 MB|/pizz/ !/pizz/noises/ /d_smolken_rubner_bass_pizz.sfz /LICENSE /readme.txt"
  "orchestra|sgossner/VSCO-2-CE|52ceb8232052f43e60090dbdccc6eff7d0252ac2|410 MB|/Strings/Violin?Section/susVib/ /Strings/Viola?Section/susvib/ /Strings/Cello?Section/susvib/ /Brass/Trumpet/sus/ /Brass/F?Horn/sus/ /Brass/Tenor?Trombone/sus/ /Woodwinds/Flute/susvib/ /Woodwinds/Clarinet/susLong/ /Percussion/Timpani/ !/Percussion/Timpani/Rolls/ /LICENSE /README.md"
  "orchestra2|sgossner/VSCO-2-CE|52ceb8232052f43e60090dbdccc6eff7d0252ac2|337 MB|/Strings/Violin?Section/Pizz/ /Strings/Violin?Section/Spic/ /Strings/Viola?Section/pizz/ /Strings/Viola?Section/spic/ /Strings/Cello?Section/pizzT/ /Strings/Cello?Section/spic/ /Brass/Trumpet/stac/ /Brass/F?Horn/stac/ /Brass/Tenor?Trombone/stac/ /Woodwinds/Flute/stac/ /Woodwinds/Clarinet/stac/ /Strings/Harp/ /Keys/Organ/ /LICENSE /README.md"
  "guitar|sfzinstruments/karoryfer.emilyguitar|b4920dc662fd9cad6dcaccdeecffdd91c8725d8c|121 MB|/notes/ /LICENSE /readme.txt"
  "bassguitar|sfzinstruments/karoryfer.growlybass|4f483268fc66b5a6d5781d421c0d11b8d08d3fc6|178 MB|/sustain/ /LICENSE /readme.txt"
  "voice|sfzinstruments/legato_vocal_tutorial|fac6461ee4c7f498b23246eced644616fa58d2ec|38 MB|/Samples/vowel_sustain/ /LICENSE /readme.txt"
)

usage() {
  echo "usage: bloodsound samples [all|NAME...]   (begin with: starter)"
  local pack name repo size
  for pack in "${PACKS[@]}"; do
    IFS='|' read -r name repo _ size _ <<<"$pack"
    if [[ -f "$DEST/$name/.commit" ]]; then size="installed"; fi
    printf '  %-12s %-44s %s\n' "$name" "$repo" "$size"
  done
}

install_pack() {
  local name repo sha size paths dir
  IFS='|' read -r name repo sha size paths <<<"$1"
  dir="$DEST/$name"
  if [[ "$(cat "$dir/.commit" 2>/dev/null || true)" == "$sha" ]]; then echo "$name is ready"; return; fi
  echo "fetching $name ($size) from github.com/$repo"
  local tmp="$DEST/.partial-$name"
  rm -rf "$tmp"
  mkdir -p "$tmp"
  git -C "$tmp" init -q
  git -C "$tmp" remote add origin "https://github.com/$repo.git"
  git -C "$tmp" config core.autocrlf false
  git -C "$tmp" config remote.origin.promisor true
  git -C "$tmp" config remote.origin.partialclonefilter blob:none
  git -C "$tmp" sparse-checkout init --no-cone
  # shellcheck disable=SC2086
  # The paths hold patterns for Git, not for the shell.
  set -f
  printf '%s\n' $paths | git -C "$tmp" sparse-checkout set --no-cone --stdin
  set +f
  git -C "$tmp" fetch -q --depth 1 --filter=blob:none origin "$sha"
  git -C "$tmp" -c advice.detachedHead=false checkout -q "$sha"
  # The checkout is verified; its packed copy would double the disk use.
  rm -rf "$tmp/.git"
  echo "$sha" > "$tmp/.commit"
  rm -rf "$dir"
  mv "$tmp" "$dir"
  echo "$name is ready"
}

[[ $# -gt 0 ]] || { usage; exit 0; }
for want in "$@"; do
  found=0
  for pack in "${PACKS[@]}"; do
    if [[ ( "$want" == all && "$pack" != starter* ) || "$want" == "${pack%%|*}" ]]; then install_pack "$pack"; found=1; fi
  done
  [[ $found == 1 ]] || { echo "bloodsound: no sample pack '$want'" >&2; usage >&2; exit 2; }
done
