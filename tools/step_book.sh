#!/usr/bin/env bash
# =============================================================
# FILE: step.sh
#
# DESCRIPTION:
# Watch a program of the book step by step in gdb.
#
# BRIEF:
# Builds a program of a chapter, or the small program of an
# instruction, and starts gdb. The program stands at the beginning
# of main. Type stepi to run one instruction, and quit to leave.
# Without a name you see all programs of the chapter.
#
#   ./code/step.sh 1 works
#   ./code/step.sh 21 shl
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 27, 2026
# UPDATE DATE: December 27, 2026
# =============================================================

# Stop at the first failed command
set -euo pipefail

# Number of the chapter and name of the program or the instruction
CHAPTER="$(printf '%02d' "$((10#${1:?type the number of the chapter}))")"
NAME="${2:-}"

# Folder of the chapter
CODE="$(cd "$(dirname "$0")" && pwd)"
FOLDER="$(echo "$CODE/$CHAPTER"-*)"
[ -d "$FOLDER" ] || { echo "There is no chapter $CHAPTER."; exit 1; }

# Show the names if none was given
[ -n "$NAME" ] || { find "$FOLDER" -maxdepth 2 -name "*.asm" -exec basename -s .asm {} \; | sort; exit 0; }
SOURCE=""
for PLACE in "$FOLDER" "$FOLDER/steps"; do
    if [ -f "$PLACE/$NAME.asm" ]; then SOURCE="$PLACE/$NAME.asm"; fi
done
[ -n "$SOURCE" ] || { echo "There is no $NAME in $FOLDER."; exit 1; }

# Build it in its own folder, with the libraries that it needs
cd "$(dirname "$SOURCE")"
LIBRARIES=/
if grep -q "extern InitWindow\|%include \"engine.inc\"" "$SOURCE"; then LIBRARIES=/nowhere; fi
if grep -q '%include "engine.inc"' "$SOURCE"; then
    "$CODE/engine/build.sh" "$NAME"
else
    RAYLIB=()
    if grep -q "extern InitWindow" "$SOURCE"; then RAYLIB=("-L$CODE/lib" -lraylib -lGL -lX11 -lm); fi
    nasm -f elf64 "$NAME.asm"
    gcc "$NAME.o" -o "$NAME" "${RAYLIB[@]}"
fi

# A program that asks the keyboard gets its input from the file next to it
INPUT=""
if [ "$LIBRARIES" = / ] && [ -f "$NAME.in" ]; then INPUT=" < $NAME.in"; fi

# Start gdb and go to the beginning of main. With a window, gdb must not find the libraries
gdb -q -ex "set disassembly-flavor intel" -ex "set sysroot $LIBRARIES" -ex "break *main" -ex "run$INPUT" -ex 'x/i $rip' "./$NAME"
