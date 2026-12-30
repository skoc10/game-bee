#!/bin/bash
# Testleri komut satırından çalıştırır.   arac/test.sh [test dosyasının adı]
cd "$(dirname "$0")/.." || exit 1
godot --headless --path . --import >/dev/null 2>&1
exec godot --headless --path . --fixed-fps 60 -s addons/gut/gut_cmdln.gd -gdir=res://test -ginclude_subdirs -gexit -glog=1 ${1:+-gselect="$1"}
