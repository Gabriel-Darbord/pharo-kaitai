#!/usr/bin/env bash
# Get the files of scripts/real-files.tsv into references/real/files, and write
# what the official compiler 0.11 and its Python runtime read from them into
# references/real/expected.
#
# usage: scripts/fetch-real-files.sh
#
# It needs curl, unzip, Java 8 or later, and Python 3 with its module venv.
# KAITAI_REFERENCES names another folder than references/.
set -euo pipefail

cd "$(dirname "$0")/.."
scripts="$PWD/scripts"
scripts/fetch-references.sh
mkdir -p "${KAITAI_REFERENCES:-references}/real/files"
cd "${KAITAI_REFERENCES:-references}/real"

compiler_version=0.11
compiler_checksum=ff89389d9dc9e770d78a24af328763cb1f8e7b31ce7766c9edf10669a060f2a2
compiler="tools/kaitai-struct-compiler-$compiler_version/bin/kaitai-struct-compiler"

checksum_of() {
  if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1
}

# get ADDRESS CHECKSUM FILE
get() {
  if [ -f "$3" ] && [ "$(checksum_of "$3")" = "$2" ]; then return; fi
  curl --fail --silent --show-error --location --retry 5 --retry-all-errors --output "$3.part" "$1" || {
    local status=$?
    echo "Failed to download $1" >&2
    rm -f "$3.part"
    return "$status"
  }
  local found
  found="$(checksum_of "$3.part")"
  if [ "$found" != "$2" ]; then
    echo "$1 has the checksum $found, expected $2" >&2
    rm -f "$3.part"
    return 1
  fi
  mv "$3.part" "$3"
}

if [ ! -x "$compiler" ]; then
  mkdir -p tools
  get "https://github.com/kaitai-io/kaitai_struct_compiler/releases/download/$compiler_version/kaitai-struct-compiler-$compiler_version.zip" \
    "$compiler_checksum" tools/compiler.zip
  unzip -q -o tools/compiler.zip -d tools
fi

if [ ! -x tools/python/bin/python ]; then
  python3 -m venv tools/python
  tools/python/bin/python -m pip install --quiet --disable-pip-version-check \
    --require-hashes --requirement "$scripts/python-requirements.txt"
fi

while IFS=$'\t' read -r description checksum _ address; do
  case "$description" in '' | '#'*) continue ;; esac
  get "$address" "$checksum" "files/$checksum"
done < "$scripts/real-files.tsv"

descriptions=()
while read -r description; do
  descriptions+=("../formats/$description.ksy")
done < <(grep -v '^#' "$scripts/real-files.tsv" | cut -f1 | sort -u)
rm -rf parsers expected
mkdir parsers
"$compiler" -- --target python --read-pos --no-auto-read --import-path ../formats \
  --outdir parsers "${descriptions[@]}" > tools/compiler.log 2>&1 || {
  cat tools/compiler.log >&2
  exit 1
}

tools/python/bin/python -I "$scripts/dump_with_python.py" \
  "$scripts/real-files.tsv" files parsers expected
cp "$scripts/real-files.tsv" real-files.tsv
echo "$(find expected -type f | wc -l | tr -d ' ') files were read with Python"
