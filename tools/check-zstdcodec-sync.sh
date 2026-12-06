#!/bin/sh
# Sources/OED/ZstdCodec.swift is a copy of VerbaMac's. Fail when they differ,
# so a fix made in one app is not lost in the other.
set -eu
url=https://raw.githubusercontent.com/btafssp/VerbaMac/main/Sources/VerbaMac/Lexicon/ZstdCodec.swift
curl -fsSL "$url" -o "${TMPDIR:-/tmp}/verbamac-ZstdCodec.swift"
if ! diff -u "${TMPDIR:-/tmp}/verbamac-ZstdCodec.swift" Sources/OED/ZstdCodec.swift; then
  echo "error: Sources/OED/ZstdCodec.swift differs from VerbaMac's copy; port the change to both repos" >&2
  exit 1
fi
echo "ok: ZstdCodec.swift matches VerbaMac"
