#!/bin/bash
# Generates one dump_<area>.sh and one load_<area>.sh per storage area
# by reading the sports3000 schema (_Area / _StorageObject / _File).
# Re-run whenever tables move between areas or areas are added.
HERE="$(cd "$(dirname "$0")" ; pwd)"
. "$HERE/env_oe.sh" || exit 1
mkdir -p "$LOG_DIR" || exit 1
cd "$LOG_DIR" || exit 1

rm -f "$HERE"/dump_*.sh.new
"$DLC/bin/_progres" -b $DB_CONNECT -p "$HERE/gen_area_scripts.p" -param "$HERE" > "$LOG_DIR/generate.log" 2>&1
RC=$?
cat "$LOG_DIR/generate.log"
if [ $RC -ne 0 ] || grep -q "GENFAILED" "$LOG_DIR/generate.log" ; then
    echo "Generation FAILED (rc=$RC)" >&2
    exit 1
fi
chmod 755 "$HERE"/*.sh
echo
echo "Generated scripts:"
ls -1 "$HERE"/dump_*.sh "$HERE"/load_*.sh
