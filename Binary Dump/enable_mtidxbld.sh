#!/bin/bash
# One-time prerequisite for INDEX_MODE=after: enables the database for
# multi-tenant index rebuild (proutil -C enablemtidxbld works online or offline).
HERE="$(cd "$(dirname "$0")" ; pwd)"
. "$HERE/env_bin.sh" || exit 1
"$DLC/bin/proutil" "$DB_NAME" -C enablemtidxbld $UTIL_OPTS < /dev/null
RC=$?
if [ $RC -ne 0 ] ; then
    echo "enablemtidxbld returned $RC (it may already be enabled - check the output above)" >&2
fi
exit 0
