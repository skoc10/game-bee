#!/bin/bash
# Sesleri ve müzikleri ses/ klasörüne üretir.   arac/ses/uret.sh [ad …]
kok="$(cd "$(dirname "$0")/../.." && pwd)"; is=${IS:-6}; mkdir -p "$kok/ses"
for i in $(seq 0 $((is - 1))); do
	blender --background --factory-startup --python-exit-code 1 --python "$kok/arac/ses/uret.py" -- "${CIKTI:-$kok/ses}" "$i/$is" "$@" 2>&1 | grep -E "^SES|Error|error|Traceback|File \"" &
done
wait
