#!/bin/bash
# Generate sporth.h header file
# Usage: header_gen.sh [output_path]
# If output_path not specified, creates sporth.h in current directory

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

OUTPUT="${1:-sporth.h}"
HEADER=$(mktemp)

echo "/* This is a generated header file */" > $HEADER
cat "$PROJECT_DIR/h/sporth.h" >> $HEADER
csplit -f "$(dirname $HEADER)/xx" "$PROJECT_DIR/h/plumber.h" '/* ---- */' >/dev/null
sh "$SCRIPT_DIR/macro_gen.sh" >> $HEADER
cat "$(dirname $HEADER)/xx01" | sed "1d" >> $HEADER
rm -f "$(dirname $HEADER)"/xx*
mv $HEADER "$OUTPUT"
