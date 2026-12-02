#!/bin/bash
# mkbeta.sh - build the 800K beta disk testers get.
#
# Differs from deploy.sh, which writes the development image straight
# into AppleWin's folder for the build-and-test loop:
#
#   - the image lands in dist/ under a dated name, ready to send;
#   - WELCOME goes on as STARTUP, so booting the disk prints a short
#     orientation and then leaves the tester at the prompt.  The
#     kernel runs STARTUP after FORTH.WORDS, and WELCOME only prints,
#     so nothing is hidden and nothing enters the source log;
#   - the paddle game that STARTUP.txt holds is on the disk as PADDLE
#     (SAMPLE_07) like every other sample, not as the boot program.
#
# Usage:  bash tools/mkbeta.sh
set -e
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
BUILD="$ROOT/build"
DIST="$ROOT/dist"
CP2="D:/cp2_1.2.0_win-x64_sc/cp2.exe"
SRCIMG="D:/AppleWin1.32.0.0/COBOL32.po"     # only for its copy of PRODOS
IMG="$DIST/FORTH-BETA-$(date +%Y%m%d).po"

echo "--- assembling ---"
bash "$HERE/mkall.sh"

echo "--- staging ---"
mkdir -p "$DIST"
cd "$BUILD"
rm -rf beta && mkdir -p beta
"$CP2" extract "$SRCIMG" PRODOS >/dev/null
mv PRODOS "beta/PRODOS#ff0000"
cp FORTH.SYSTEM "beta/FORTH.SYSTEM#ff2000"
cp FORTH.GFX    "beta/FORTH.GFX#060000"
cp FORTH.SND    "beta/FORTH.SND#060000"
cp SHAPES.SHP   "beta/SHAPES.SHP#060000"
cp TUNES.SND    "beta/TUNES.SND#060000"
txt () { sed 's/\r$//' "$1" | tr '\n' '\r' > "beta/$2#040000"; }   # ProDOS wants CR
txt "$ROOT/FORTH.WORDS.txt" FORTH.WORDS
txt "$ROOT/WELCOME.txt"     STARTUP
txt "$ROOT/CHOOSER.txt"     CHOOSER
txt "$ROOT/SAMPLE_01.txt"   MATH
txt "$ROOT/SAMPLE_02.txt"   MONEY
txt "$ROOT/SAMPLE_03.txt"   SCREEN
txt "$ROOT/SAMPLE_04.txt"   BITS
txt "$ROOT/SAMPLE_05.txt"   SEQ
txt "$ROOT/SAMPLE_06.txt"   MUSIC
txt "$ROOT/SAMPLE_07.txt"   PADDLE

echo "--- building $(basename "$IMG") ---"
rm -f "$IMG"
"$CP2" cdi "$IMG" 800k prodos >/dev/null
"$CP2" mv "$IMG" : FORTH >/dev/null          # ":" selects the volume itself
cd beta && "$CP2" add --overwrite --from-naps "$IMG" $(ls) >/dev/null

echo "--- catalogue ---"
"$CP2" catalog "$IMG"

# Every file has to be there, and with the right type: a sample saved as
# BIN instead of TXT would fail at LOAD and look like a kernel bug.
want="PRODOS FORTH.SYSTEM FORTH.GFX FORTH.SND SHAPES.SHP TUNES.SND
      FORTH.WORDS STARTUP CHOOSER MATH MONEY SCREEN BITS SEQ MUSIC PADDLE"
cat=$("$CP2" catalog "$IMG")
miss=0
for f in $want; do
  echo "$cat" | grep -qE "(^|[^A-Z.])$f( |\$)" || { echo "  MISSING $f"; miss=1; }
done
[ $miss = 0 ] && echo "  all 16 files present" || { echo "  DISK INCOMPLETE"; exit 1; }
echo "  $IMG"
