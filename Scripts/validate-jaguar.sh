#!/bin/sh
# Run on the G5 with read-only copies from the Jaguar 6C115 target.
set -eu
export LC_ALL=C
bundle=$1
reference=$2
binary="$bundle/Contents/MacOS/Flow2Keyboard"
extensions="$reference/System/Library/Extensions"
report="$bundle/../validation"
mkdir -p "$report"

plutil -lint "$bundle/Contents/Info.plist"
file "$binary"
otool -hv "$binary" > "$report/header.txt"
grep -E 'MH_MAGIC[[:space:]]+PPC[[:space:]]+ALL.*OBJECT' "$report/header.txt"
otool -l "$binary" > "$report/load-commands.txt"
grep 'sectname __constructor' "$report/load-commands.txt"
grep 'sectname __destructor' "$report/load-commands.txt"
otool -rv "$binary" > "$report/relocations.txt"
otool -tv "$binary" > "$report/instructions.txt"
nm -g "$binary" > "$report/symbols.txt"
grep ' D _kmod_info$' "$report/symbols.txt"

nm -u "$binary" | sort -u > "$report/undefined.txt"
nm -g "$reference/mach_kernel" \
    "$extensions/IOHIDFamily.kext/Contents/MacOS/IOHIDFamily" \
    "$extensions/IOHIDSystem.kext/Contents/MacOS/IOHIDSystem" > "$report/providers.txt"
awk '$2 ~ /^[A-Z]$/ && $2 != "U" {print $3}' "$report/providers.txt" |
    sort -u > "$report/exports.txt"
comm -23 "$report/undefined.txt" "$report/exports.txt" > "$report/missing.txt"
if [ -s "$report/missing.txt" ]; then
    cat "$report/missing.txt" >&2
    exit 1
fi
printf 'Undefined symbols present in Jaguar providers: %s\n' "$(wc -l < "$report/undefined.txt")"
