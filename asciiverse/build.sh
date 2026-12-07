#!/bin/sh
# Builds nyancat into out/. Plain C99 and the C library, nothing else; the
# compiler comes from the environment, so one script serves every target
# (see .github/workflows/release.yml):
#
#   asciiverse/build.sh                                         # Linux, macOS
#   LDFLAGS="-static -s" asciiverse/build.sh                    # Alpine, static
#   CC=x86_64-w64-mingw32-gcc LDFLAGS="-static -s" EXE=.exe asciiverse/build.sh
set -eu
cd "$(dirname "$0")/.."
CC="${CC:-cc}"
CFLAGS="${CFLAGS:--O2}"
LDFLAGS="${LDFLAGS:-}"
EXE="${EXE:-}"
mkdir -p out
$CC -std=c99 $CFLAGS -Wall -Wextra -Wwrite-strings src/nyancat.c $LDFLAGS -o "out/nyancat$EXE"
echo "built nyancat$EXE"
