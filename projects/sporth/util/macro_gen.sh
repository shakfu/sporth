#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "enum {"
echo "SP_DUMMY = SPORTH_FOFFSET - 1,"
cat "$PROJECT_DIR/h/ugens.h" |\
sed 's/SPORTH_UGEN(\(.*\))/\1/' |\
sed "s/ //g" | cut -d ',' -f 3 |\
sed "s/$/,/"
echo "SPORTH_LAST"
echo "};"
