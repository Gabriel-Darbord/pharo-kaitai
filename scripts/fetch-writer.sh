#!/usr/bin/env bash
# Build the JVM compiler from its main sources. Keep all dependencies and
# generated files outside the Pharo packages and the 0.11 reader comparison.
set -euo pipefail
cd "$(dirname "$0")/.."
scripts="$PWD/scripts"
scripts/fetch-references.sh
cd "${KAITAI_REFERENCES:-references}"
mkdir -p writer
cd writer

checkout() {
  if [ ! -e "$1/.git" ]; then git init --quiet "$1"; fi
  if [ "$(git -C "$1" rev-parse --verify --quiet HEAD)" != "$2" ]; then
    git -C "$1" fetch --quiet --depth 1 "https://github.com/kaitai-io/kaitai_struct_$1.git" "$2"
    git -C "$1" checkout --quiet --detach FETCH_HEAD
  fi
}
compiler=469a5bcbe7122066c774e3f85cb6e0e1a98d8dc5
checkout compiler "$compiler"
checkout python_runtime 54076c90b5c81348c0d4d005d769247d0497a007
mkdir -p lib
while read -r hash artifact; do
  file="lib/${artifact##*/}"
  if [ ! -f "$file" ]; then
    curl -fsSL --retry 4 "https://repo.maven.apache.org/maven2/$artifact" -o "$file"
  fi
  echo "$hash  $file" | shasum -a 256 -c -
done < "$scripts/writer-jars.lock"

# Version.scala is normally supplied by the packaging build.
cat >Version.scala <<VERSION
package io.kaitai.struct
object Version {
  val name = "kaitai-struct-compiler"
  val version = "0.12-SNAPSHOT"
  val gitCommit = "$compiler"
  val gitTime = "$(git -C compiler log -1 --format=%cI)"
}
VERSION
rm -rf classes generated
mkdir -p classes generated/testwrite
find compiler/{shared,jvm}/src/main/scala -name '*.scala' > sources
java -XX:ActiveProcessorCount=2 -cp 'lib/*' scala.tools.nsc.Main -usejavacp -d classes Version.scala @sources >build.log 2>&1 || { tail -100 build.log; exit 1; }
cd ../tests
# The compiler rejects multibyte terminators in write mode. No specwrite
# module imports those formats. Missing imports fail discovery below.
formats=()
for f in formats/*.ksy; do
  case "$f" in formats/str_pad_term_utf16.ksy|formats/term_strz_utf16_v[1-4].ksy) continue ;; esac
  formats+=("$f")
done
java -XX:ActiveProcessorCount=2 -cp '../writer/lib/*:../writer/classes' io.kaitai.struct.JavaMain \
  -t python --read-write --python-package testwrite -I ../formats -I formats/ks_path \
  -d ../writer/generated/testwrite "${formats[@]}" >../writer/compiler.log 2>&1 || { cat ../writer/compiler.log; exit 1; }
python3 -I "$scripts/writer_cases.py"

cd "$scripts/.."
python3 -I scripts/encoding_cases.py
