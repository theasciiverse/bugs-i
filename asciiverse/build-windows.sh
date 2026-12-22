#!/bin/sh
# Windows build, x64 and ARM64, in MSYS2 (UCRT64 and CLANGARM64, with
# clang): against PDCurses 3.9 (asciiverse/win-pdcurses.sh), linked
# statically, with asciiverse/win-compat.h for the POSIX calls MinGW lacks,
# asciiverse/win/ for Unix-only headers and asciiverse/win-curses/ for
# ncurses' names. Leaves stage-win/, laid out as the other archives with
# bugs-i.exe at the top; the release workflow zips it.
set -eu
cd "$(dirname "$0")/.."
export CC="${CC:-clang}"
sh asciiverse/win-pdcurses.sh
pdc=$(cygpath -m "$PWD/build/pdcurses"); hw=$(cygpath -m "$PWD/asciiverse")
WFLAGS="-std=gnu11 -O2 -DPDC_WIDE -DPDC_FORCE_UTF8 -DNOMACROS -DNCURSES_MOUSE_VERSION=2 -I$hw/win-curses -I$pdc -I$hw/win -include $hw/win-compat.h"
WLIBS="-static $pdc/pdcurses.a -lpthread"
rm -rf stage-win && mkdir -p stage-win
$CC $WFLAGS -o stage-win/bugs-i.exe bugs.c loop.c meat.c screen.c startup.c state.c $WLIBS
strip stage-win/bugs-i.exe
cp PATCHES.md README README.rst README.linux stage-win/
