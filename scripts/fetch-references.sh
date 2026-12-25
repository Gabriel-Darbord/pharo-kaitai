#!/usr/bin/env bash
# Get the official tests and the library of formats of Kaitai Struct, each at a
# fixed commit, into references/tests and references/formats.
#
# usage: scripts/fetch-references.sh
#
# KAITAI_REFERENCES names another folder than references/.
set -euo pipefail

cd "$(dirname "$0")/.."
target="${KAITAI_REFERENCES:-references}"
mkdir -p "$target"

fetch() {
  local name="$1" repository="$2" commit="$3"
  if [ "$(git -C "$target/$name" rev-parse --verify --quiet HEAD 2>/dev/null)" = "$commit" ] \
    && [ -e "$target/$name/.git" ]; then
    echo "$name is at $commit already"
    return
  fi
  [ -e "$target/$name/.git" ] || git init --quiet "$target/$name"
  git -C "$target/$name" fetch --quiet --depth 1 "https://github.com/$repository.git" "$commit"
  git -C "$target/$name" checkout --quiet --force --detach FETCH_HEAD
  echo "$name is at $commit"
}

fetch tests kaitai-io/kaitai_struct_tests 8c9dc3dca19b865ab2be69e26decebd7cb693be1
fetch formats kaitai-io/kaitai_struct_formats 41667e5bf0ba10a454e20f2f059aa1750f4c9a7f
