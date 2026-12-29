#!/usr/bin/env bash
# =============================================================
# FILE: make_code.sh
#
# DESCRIPTION:
# Make the folder of the FREE book out of the weeks.
#
# BRIEF:
# The book has one folder for each chapter, for example
# ~/code/12-first-program. This course has one folder for each
# week. The programs are the same. This script copies them to
# ~/code, so that every line of the book works as it is printed.
#
#   ./make_code.sh
#   ./make_code.sh ~/other
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 27, 2026
# UPDATE DATE: December 27, 2026
# =============================================================

# Stop at the first failed command
set -euo pipefail

# Folder of the course and folder of the book
COURSE="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-$HOME/code}"

# The parts that all chapters share
mkdir -p "$TARGET"
for NAME in engine lib wads 72-items; do
    cp -r "$COURSE/$NAME" "$TARGET/"
done

# One folder for each chapter, without the files that are no code
while read -r WEEK CHAPTER; do
    find "$COURSE/$WEEK" -mindepth 1 -maxdepth 1 ! -name "*.md" ! -name "*-SLIDES.pdf" ! -name slides ! -name img | while read -r FILE; do
        mkdir -p "$TARGET/$CHAPTER"
        cp -r "$FILE" "$TARGET/$CHAPTER/"
    done
done < "$COURSE/weeks.txt"

# The helper of the book
cp "$COURSE/tools/step_book.sh" "$TARGET/step.sh"
echo "Built: $TARGET"
