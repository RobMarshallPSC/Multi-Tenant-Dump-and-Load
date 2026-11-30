#!/bin/bash
# Generates bdump_<area>.sh / bload_<area>.sh (one pair per storage area)
# and tenants.lst from the sports3000 schema.  Re-run after schema changes
# (tables moved between areas, new areas, new tenants).
# Needs a SUPER-TENANT login in the _progres connection (-pf file).
HERE="$(cd "$(dirname "$0")" ; pwd)"
. "$HERE/env_bin.sh" || exit 1
mkdir -p "$LOG_DIR" || exit 1
cd "$LOG_DIR" || exit 1

# ABL client connection (shared-memory, self-service).  Override ABL_CONNECT
# in env_bin.sh for client/server, e.g. "-db sports3000 -H dbhost -S 20000 -pf x.pf"
ABL_CONNECT="${ABL_CONNECT:--db $DB_NAME $UTIL_OPTS}"

"$DLC/bin/_progres" -b $ABL_CONNECT -p "$HERE/gen_bin_scripts.p" -param "$HERE" > "$LOG_DIR/generate_bin.log" 2>&1
RC=$?
cat "$LOG_DIR/generate_bin.log"
if [ $RC -ne 0 ] || grep -q "GENFAILED" "$LOG_DIR/generate_bin.log" ; then
    echo "Generation FAILED (rc=$RC)" >&2
    exit 1
fi
chmod 755 "$HERE"/*.sh
echo
echo "Generated:"
ls -1 "$HERE"/bdump_*.sh "$HERE"/bload_*.sh "$HERE"/tenants.lst
