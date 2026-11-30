#!/bin/bash
# =====================================================================
# bin_lib.sh
#
# Shared binary dump/load functions used by generated:
#
#   bdump_<area>.sh
#   bload_<area>.sh
#
# Caller must define:
#
#   HERE
#   AREA
#   AREA_DIR
#   TABLES
#
# TABLES format:
#
#   table|dump-name|multi-tenant-flag
#
# Example:
#
#   Bin|bin|1
#   InventoryTrans|inventorytrans|0
#
# Required environment variables:
#
#   DLC
#   DB_NAME
#   BIN_ROOT
#   LOG_DIR
#   SOURCE_TENANT
#   TARGET_TENANT
#   INDEX_MODE
#
# Optional environment variables:
#
#   REQUIRE_ONLINE=yes|no
REQUIRE_ONLINE=yes
#
# Authentication options may be supplied separately:
#
#   SOURCE_UTIL_OPTS=(
#       -U "sportsadmin@SportsOriginal"
#       -P "sportsadmin"
#   )
SOURCE_UTIL_OPTS=( -U "sportsadmin@SportsOriginal" -P "sportsadmin")
#
#   TARGET_UTIL_OPTS=(
#       -U "tenant2admin@Tenant2"
#       -P "tenant2admin"
#   )
TARGET_UTIL_OPTS=( -U "tenant2admin@Tenant2" -P "tenant2admin")
#
# UTIL_OPTS remains supported as a fallback:
#
#   UTIL_OPTS=(
#       -U "sportsadmin@SportsOriginal"
#       -P "sportsadmin"
#   )
#UTIL_OPTS=( -U "sportsadmin@SportsOriginal" -P "sportsadmin")
#
# Legacy scalar values are also supported:
#
#   SOURCE_UTIL_OPTS="-U sportsadmin@SportsOriginal -P sportsadmin"
#   TARGET_UTIL_OPTS="-U tenant2admin@Tenant2 -P tenant2admin"
#SOURCE_UTIL_OPTS="-U sportsadmin@SportsOriginal -P sportsadmin"
#TARGET_UTIL_OPTS="-U tenant2admin@Tenant2 -P tenant2admin"
#
# Tenant behavior:
#
#   Dump:
#       MT table + SOURCE_TENANT != ALL
#           tenant SOURCE_TENANT
#
#       Non-MT table or SOURCE_TENANT=ALL
#           no tenant qualifier
#
#   Load:
#       MT table + TARGET_TENANT != ALL
#           tenant TARGET_TENANT
#
#       Non-MT table or TARGET_TENANT=ALL
#           no tenant qualifier
#
# Example tenant copy:
#
#   SOURCE_TENANT="SportsOriginal"
#   TARGET_TENANT="Tenant2"
SOURCE_TENANT="SportsOriginal"
TARGET_TENANT="Tenant2"
#
#   Benefits_1T_SportsOriginal.bd
#       is loaded using:
#
#   tenant Tenant2
#
# Every PROUTIL invocation redirects stdin from /dev/null so it cannot
# consume TABLES or tenants.lst input.
# =====================================================================


# ---------------------------------------------------------------------
# Return current time for status messages.
# ---------------------------------------------------------------------
_ts() {
    date +%T
}


# ---------------------------------------------------------------------
# Write an error to stderr.
# ---------------------------------------------------------------------
_bin_error() {
    printf '%s\n' "$*" >&2
}


# ---------------------------------------------------------------------
# Apply backward-compatible tenant defaults.
#
# If SOURCE_TENANT and TARGET_TENANT are not explicitly set, TENANTS is
# used as the legacy value.
# ---------------------------------------------------------------------
_bin_set_tenant_defaults() {
    if [ -z "${SOURCE_TENANT:-}" ] ; then
        SOURCE_TENANT="${TENANTS:-ALL}"
    fi

    if [ -z "${TARGET_TENANT:-}" ] ; then
        TARGET_TENANT="$SOURCE_TENANT"
    fi
}


# ---------------------------------------------------------------------
# Validate required configuration.
# ---------------------------------------------------------------------
_bin_require_vars() {
    local name
    local missing=0

    _bin_set_tenant_defaults

    for name in \
        DLC \
        DB_NAME \
        BIN_ROOT \
        LOG_DIR \
        AREA \
        AREA_DIR \
        TABLES \
        SOURCE_TENANT \
        TARGET_TENANT \
        INDEX_MODE
    do
        if [ -z "${!name+x}" ] || [ -z "${!name}" ] ; then
            _bin_error \
                "BINCONFIGFAILED required variable $name is not set"

            missing=1
        fi
    done

    if [ ! -x "$DLC/bin/proutil" ] ; then
        _bin_error \
            "BINCONFIGFAILED $DLC/bin/proutil is not executable"

        missing=1
    fi

    if [ "$SOURCE_TENANT" != "ALL" ] &&
       [[ "$SOURCE_TENANT" == *'|'* ||
          "$SOURCE_TENANT" == *'/'* ]] ; then

        _bin_error \
            "BINCONFIGFAILED invalid SOURCE_TENANT: $SOURCE_TENANT"

        missing=1
    fi

    if [ "$TARGET_TENANT" != "ALL" ] &&
       [[ "$TARGET_TENANT" == *'|'* ||
          "$TARGET_TENANT" == *'/'* ]] ; then

        _bin_error \
            "BINCONFIGFAILED invalid TARGET_TENANT: $TARGET_TENANT"

        missing=1
    fi

    case "$INDEX_MODE" in
        inline|after|none)
            ;;

        *)
            _bin_error \
                "BINCONFIGFAILED INDEX_MODE must be inline, after, or none; got '$INDEX_MODE'"

            missing=1
            ;;
    esac

    [ $missing -eq 0 ]
}


# ---------------------------------------------------------------------
# Append options from a named variable to BIN_PROUTIL_CMD.
#
# Supports:
#
#   Bash indexed array
#   Legacy whitespace-delimited scalar
#
# Usage:
#
#   _bin_append_options SOURCE_UTIL_OPTS
# ---------------------------------------------------------------------
_bin_append_options() {
    local option_variable=$1
    local declaration
    local legacy_value
    local legacy_options=()

    declaration="$(
        declare -p "$option_variable" 2>/dev/null
    )"

    if [[ "$declaration" == "declare -a "* ]] ; then

        case "$option_variable" in
            SOURCE_UTIL_OPTS)
                BIN_PROUTIL_CMD+=(
                    "${SOURCE_UTIL_OPTS[@]}"
                )
                ;;

            TARGET_UTIL_OPTS)
                BIN_PROUTIL_CMD+=(
                    "${TARGET_UTIL_OPTS[@]}"
                )
                ;;

            UTIL_OPTS)
                BIN_PROUTIL_CMD+=(
                    "${UTIL_OPTS[@]}"
                )
                ;;
        esac

        return 0
    fi

    if [ -n "${!option_variable:-}" ] ; then
        legacy_value="${!option_variable}"

        read -r -a legacy_options <<< "$legacy_value"

        BIN_PROUTIL_CMD+=(
            "${legacy_options[@]}"
        )
    fi
}


# ---------------------------------------------------------------------
# Build the PROUTIL command prefix.
#
# Usage:
#
#   _bin_proutil_prefix source
#   _bin_proutil_prefix target
#
# Source precedence:
#
#   SOURCE_UTIL_OPTS
#   UTIL_OPTS
#
# Target precedence:
#
#   TARGET_UTIL_OPTS
#   UTIL_OPTS
#
# Result:
#
#   BIN_PROUTIL_CMD
# ---------------------------------------------------------------------
_bin_proutil_prefix() {
    local operation_side=$1

    BIN_PROUTIL_CMD=(
        "$DLC/bin/proutil"
        "$DB_NAME"
    )

    case "$operation_side" in
        source)

            if declare -p SOURCE_UTIL_OPTS \
                >/dev/null 2>&1 ; then

                _bin_append_options SOURCE_UTIL_OPTS

            elif declare -p UTIL_OPTS \
                >/dev/null 2>&1 ; then

                _bin_append_options UTIL_OPTS
            fi
            ;;

        target)

            if declare -p TARGET_UTIL_OPTS \
                >/dev/null 2>&1 ; then

                _bin_append_options TARGET_UTIL_OPTS

            elif declare -p UTIL_OPTS \
                >/dev/null 2>&1 ; then

                _bin_append_options UTIL_OPTS
            fi
            ;;

        *)
            _bin_error \
                "BINCONFIGFAILED invalid PROUTIL operation side: $operation_side"

            return 1
            ;;
    esac

    return 0
}


# ---------------------------------------------------------------------
# Write a shell-safe command to the operation log.
#
# Password values following -P or -password are redacted.
# ---------------------------------------------------------------------
_bin_log_command() {
    local log=$1
    shift

    local arg
    local redact_next=0

    {
        printf 'COMMAND:'

        for arg in "$@" ; do

            if [ $redact_next -eq 1 ] ; then
                printf ' %q' '<redacted>'

                redact_next=0
                continue
            fi

            printf ' %q' "$arg"

            case "$arg" in
                -P|-password)
                    redact_next=1
                    ;;
            esac

        done

        printf '\n'

    } >> "$log"
}


# ---------------------------------------------------------------------
# Extract record count from binary dump output.
#
# Supported forms:
#
#   Dumped 1117 records. (13932)
#   1117 records dumped.
# ---------------------------------------------------------------------
_bin_dump_count() {
    sed -n \
        -e 's/^Dumped[[:space:]]\+\([0-9][0-9]*\)[[:space:]]\+records\..*/\1/p' \
        -e 's/^\([0-9][0-9]*\)[[:space:]]\+records[[:space:]]\+dumped.*/\1/p' \
        "$1" |
    tail -1
}


# ---------------------------------------------------------------------
# Extract record count from binary load output.
#
# Supported forms:
#
#   Loaded 1117 records.
#   1117 records loaded.
# ---------------------------------------------------------------------
_bin_load_count() {
    sed -n \
        -e 's/^Loaded[[:space:]]\+\([0-9][0-9]*\)[[:space:]]\+records\..*/\1/p' \
        -e 's/^\([0-9][0-9]*\)[[:space:]]\+records[[:space:]]\+loaded.*/\1/p' \
        "$1" |
    tail -1
}


# ---------------------------------------------------------------------
# Verify database is running in multi-user mode when required.
#
# Do not use authentication options for this check.
# ---------------------------------------------------------------------
bin_check_online() {
    local rc

    if [ "${REQUIRE_ONLINE:-no}" != "yes" ] ; then
        return 0
    fi

    "$DLC/bin/proutil" "$DB_NAME" \
        -C holder \
        > /dev/null 2>&1 < /dev/null

    rc=$?

    if [ $rc -ne 16 ] ; then
        _bin_error \
            "Database $DB_NAME is not running in multi-user mode (holder rc=$rc)."

        _bin_error \
            "Start it with proserve, or set REQUIRE_ONLINE=no."

        return 1
    fi

    return 0
}


# =====================================================================
# BINARY DUMP
# =====================================================================

bin_dump_area() {
    local out="$BIN_ROOT/$AREA_DIR"
    local log="$LOG_DIR/bdump_${AREA_DIR}_$(date +%Y%m%d_%H%M%S).log"
    local manifest="$out/manifest.lst"
    local manifest_tmp

    local fails=0
    local ok=0

    local tbl
    local dmp
    local mt
    local tmp
    local rc
    local cnt
    local file
    local expected_file
    local before_stamp

    _bin_require_vars || return 1

    mkdir -p "$out" "$LOG_DIR" || return 1

    bin_check_online || return 1

    manifest_tmp="$(
        mktemp "$out/.manifest.XXXXXX"
    )" || return 1

    : > "$manifest_tmp"

    echo \
        "[$(_ts)] binary dump of area $AREA -> $out  (source tenant: $SOURCE_TENANT, log: $log)"

    while IFS='|' read -r tbl dmp mt ; do

        if [ -z "$tbl" ] ; then
            continue
        fi

        case "$mt" in
            0|1)
                ;;

            *)
                echo \
                    "BDUMPFAILED table $tbl - invalid multi-tenant flag '$mt'" \
                    | tee -a "$log" >&2

                fails=$((fails + 1))
                continue
                ;;
        esac

        tmp="$(mktemp)" || {
            echo \
                "BDUMPFAILED table $tbl - unable to create temporary log" \
                | tee -a "$log" >&2

            fails=$((fails + 1))
            continue
        }

        before_stamp="$(date +%s)"

        _bin_proutil_prefix source || {
            rm -f "$tmp"

            fails=$((fails + 1))
            continue
        }

        # -------------------------------------------------------------
        # MT table, single source tenant.
        # -------------------------------------------------------------
        if [ "$mt" = "1" ] &&
           [ "$SOURCE_TENANT" != "ALL" ] ; then

            echo \
                "[$(_ts)]   dumping $tbl tenant $SOURCE_TENANT"

            _bin_log_command \
                "$log" \
                "${BIN_PROUTIL_CMD[@]}" \
                -C dump \
                "$tbl" \
                "$out" \
                tenant \
                "$SOURCE_TENANT"

            "${BIN_PROUTIL_CMD[@]}" \
                -C dump \
                "$tbl" \
                "$out" \
                tenant \
                "$SOURCE_TENANT" \
                > "$tmp" 2>&1 < /dev/null

        # -------------------------------------------------------------
        # Non-MT table or SOURCE_TENANT=ALL.
        # -------------------------------------------------------------
        else

            if [ "$mt" = "1" ] ; then
                echo \
                    "[$(_ts)]   dumping $tbl (all applicable tenant data)"
            else
                echo \
                    "[$(_ts)]   dumping $tbl (non-MT table)"
            fi

            _bin_log_command \
                "$log" \
                "${BIN_PROUTIL_CMD[@]}" \
                -C dump \
                "$tbl" \
                "$out"

            "${BIN_PROUTIL_CMD[@]}" \
                -C dump \
                "$tbl" \
                "$out" \
                > "$tmp" 2>&1 < /dev/null
        fi

        rc=$?

        {
            printf \
                '\n=== dump %s, source tenant %s (rc=%s)\n' \
                "$tbl" \
                "$SOURCE_TENANT" \
                "$rc"

            cat "$tmp"

            printf '\n'

        } >> "$log"

        cnt="$(
            _bin_dump_count "$tmp"
        )"

        if [ $rc -ne 0 ] ; then
            echo \
                "BDUMPFAILED table $tbl - proutil rc=$rc - see $log" \
                | tee -a "$log" >&2

            rm -f "$tmp"

            fails=$((fails + 1))
            continue
        fi

        # -------------------------------------------------------------
        # Locate actual dump file.
        # -------------------------------------------------------------
        file=""

        if [ "$mt" = "1" ] &&
           [ "$SOURCE_TENANT" != "ALL" ] ; then

            expected_file="$out/${tbl}_1T_${SOURCE_TENANT}.bd"

            if [ -f "$expected_file" ] ; then
                file="$expected_file"
            fi

        else

            if [ -f "$out/$dmp.bd" ] ; then
                file="$out/$dmp.bd"
            fi

            if [ -z "$file" ] &&
               [ -f "$out/$tbl.bd" ] ; then

                file="$out/$tbl.bd"
            fi
        fi

        # Conservative fallback: accept one recently-created matching
        # binary dump file.
        if [ -z "$file" ] ; then
            local candidates=()

            while IFS= read -r expected_file ; do
                candidates+=(
                    "$expected_file"
                )

            done < <(
                find "$out" \
                    -maxdepth 1 \
                    -type f \
                    -iname "${tbl}*.bd" \
                    -newermt "@$before_stamp" \
                    -print \
                    2>/dev/null
            )

            if [ ${#candidates[@]} -eq 1 ] ; then
                file="${candidates[0]}"
            fi
        fi

        if [ -z "$file" ] ||
           [ ! -f "$file" ] ; then

            echo \
                "BDUMPVERIFYFAILED table $tbl - proutil succeeded but its dump file could not be identified" \
                | tee -a "$log" >&2

            {
                echo
                echo "Output directory contents:"
                ls -la "$out"
                echo

            } >> "$log" 2>&1

            rm -f "$tmp"

            fails=$((fails + 1))
            continue
        fi

        # -------------------------------------------------------------
        # Manifest format:
        #
        # table|filename|mt-flag|record-count|bytes|source-tenant
        #
        # The sixth field records the tenant from which the dump was
        # created.
        # -------------------------------------------------------------
        printf '%s|%s|%s|%s|%s|%s\n' \
            "$tbl" \
            "$(basename "$file")" \
            "$mt" \
            "${cnt:-?}" \
            "$(stat -c %s "$file")" \
            "$SOURCE_TENANT" \
            >> "$manifest_tmp"

        echo \
            "[$(_ts)]   dumped $tbl -> $(basename "$file") (${cnt:-?} records)"

        ok=$((ok + 1))

        rm -f "$tmp"

    done <<< "$TABLES"

    if [ $fails -gt 0 ] ; then
        rm -f "$manifest_tmp"

        echo \
            "BDUMPFAILED area $AREA: $fails table(s) failed, $ok ok - existing manifest not replaced; see $log" \
            >&2

        return 1
    fi

    mv -f \
        "$manifest_tmp" \
        "$manifest" \
        || return 1

    echo \
        "[$(_ts)] binary dump of area $AREA completed OK ($ok tables, source tenant: $SOURCE_TENANT)"

    return 0
}


# =====================================================================
# BINARY LOAD
# =====================================================================

bin_load_area() {
    local src="$BIN_ROOT/$AREA_DIR"
    local manifest="$src/manifest.lst"
    local log="$LOG_DIR/bload_${AREA_DIR}_$(date +%Y%m%d_%H%M%S).log"

    local fails=0
    local ok=0

    local tbl
    local dmp
    local mt
    local tmp
    local rc
    local cnt
    local expected
    local expected_size
    local actual_size
    local file
    local manifest_file
    local manifest_mt
    local manifest_source_tenant
    local line_count
    local effective_index_mode
    local index_failed
    local tn
    local trc

    _bin_require_vars || return 1

    mkdir -p "$LOG_DIR" || return 1

    if [ ! -d "$src" ] ; then
        _bin_error \
            "BLOADFAILED no dump directory $src"

        return 1
    fi

    if [ ! -r "$manifest" ] ; then
        _bin_error \
            "BLOADFAILED manifest is missing or unreadable: $manifest"

        return 1
    fi

    bin_check_online || return 1

    echo \
        "[$(_ts)] binary load of area $AREA from $src  (source tenant: $SOURCE_TENANT, target tenant: $TARGET_TENANT, mode: $INDEX_MODE, log: $log)"

    while IFS='|' read -r tbl dmp mt ; do

        if [ -z "$tbl" ] ; then
            continue
        fi

        case "$mt" in
            0|1)
                ;;

            *)
                echo \
                    "BLOADFAILED table $tbl - invalid multi-tenant flag '$mt'" \
                    | tee -a "$log" >&2

                fails=$((fails + 1))
                continue
                ;;
        esac

        line_count="$(
            awk \
                -F'|' \
                -v t="$tbl" \
                '$1 == t { n++ } END { print n+0 }' \
                "$manifest"
        )"

        if [ "$line_count" -ne 1 ] ; then
            echo \
                "BLOADFAILED table $tbl - expected exactly one manifest entry, found $line_count" \
                | tee -a "$log" >&2

            fails=$((fails + 1))
            continue
        fi

        # -------------------------------------------------------------
        # Manifest format:
        #
        # table|filename|mt-flag|record-count|bytes|source-tenant
        #
        # Older five-field manifests remain supported. If the sixth
        # field is absent, SOURCE_TENANT is used.
        # -------------------------------------------------------------
        IFS='|' read -r \
            _ \
            manifest_file \
            manifest_mt \
            expected \
            expected_size \
            manifest_source_tenant \
            < <(
                awk \
                    -F'|' \
                    -v t="$tbl" \
                    '$1 == t { print; exit }' \
                    "$manifest"
            )

        if [ -z "$manifest_source_tenant" ] ; then
            manifest_source_tenant="$SOURCE_TENANT"
        fi

        if [ "$manifest_mt" != "$mt" ] ; then
            echo \
                "BLOADFAILED table $tbl - manifest MT flag '$manifest_mt' differs from generated script flag '$mt'" \
                | tee -a "$log" >&2

            fails=$((fails + 1))
            continue
        fi

        if [ -z "$manifest_file" ] ||
           [ "$(basename "$manifest_file")" != "$manifest_file" ] ; then

            echo \
                "BLOADFAILED table $tbl - invalid manifest filename '$manifest_file'" \
                | tee -a "$log" >&2

            fails=$((fails + 1))
            continue
        fi

        file="$src/$manifest_file"

        if [ ! -f "$file" ] ; then
            echo \
                "BLOADFAILED table $tbl - manifest dump file not found: $file" \
                | tee -a "$log" >&2

            fails=$((fails + 1))
            continue
        fi

        if [[ "$expected_size" =~ ^[0-9]+$ ]] ; then

            actual_size="$(
                stat -c %s "$file"
            )"

            if [ "$actual_size" != "$expected_size" ] ; then
                echo \
                    "BLOADFAILED table $tbl - file size $actual_size differs from manifest $expected_size" \
                    | tee -a "$log" >&2

                fails=$((fails + 1))
                continue
            fi
        fi

        # -------------------------------------------------------------
        # Determine indexing strategy.
        #
        # Non-MT tables cannot use mtidxbuild. When INDEX_MODE=after,
        # build their indexes during load.
        # -------------------------------------------------------------
        effective_index_mode="$INDEX_MODE"

        if [ "$mt" = "0" ] &&
           [ "$INDEX_MODE" = "after" ] ; then

            effective_index_mode="inline"

            echo \
                "[$(_ts)]   NOTE: $tbl is non-MT; using inline index build"
        fi

        tmp="$(mktemp)" || {
            echo \
                "BLOADFAILED table $tbl - unable to create temporary log" \
                | tee -a "$log" >&2

            fails=$((fails + 1))
            continue
        }

        _bin_proutil_prefix target || {
            rm -f "$tmp"

            fails=$((fails + 1))
            continue
        }

        echo \
            "[$(_ts)]   loading $tbl <- $(basename "$file") (source: $manifest_source_tenant, target: $TARGET_TENANT)"

        # -------------------------------------------------------------
        # MT table, single target tenant.
        #
        # The filename may identify a different source tenant:
        #
        #   Benefits_1T_SportsOriginal.bd
        #
        # while the load targets:
        #
        #   tenant Tenant2
        # -------------------------------------------------------------
        if [ "$mt" = "1" ] &&
           [ "$TARGET_TENANT" != "ALL" ] ; then

            if [ "$effective_index_mode" = "inline" ] ; then

                _bin_log_command \
                    "$log" \
                    "${BIN_PROUTIL_CMD[@]}" \
                    -C load \
                    "$file" \
                    tenant \
                    "$TARGET_TENANT" \
                    build indexes

                "${BIN_PROUTIL_CMD[@]}" \
                    -C load \
                    "$file" \
                    tenant \
                    "$TARGET_TENANT" \
                    build indexes \
                    > "$tmp" 2>&1 < /dev/null

            else

                _bin_log_command \
                    "$log" \
                    "${BIN_PROUTIL_CMD[@]}" \
                    -C load \
                    "$file" \
                    tenant \
                    "$TARGET_TENANT"

                "${BIN_PROUTIL_CMD[@]}" \
                    -C load \
                    "$file" \
                    tenant \
                    "$TARGET_TENANT" \
                    > "$tmp" 2>&1 < /dev/null
            fi

        # -------------------------------------------------------------
        # Non-MT table or TARGET_TENANT=ALL.
        # -------------------------------------------------------------
        else

            if [ "$effective_index_mode" = "inline" ] ; then

                _bin_log_command \
                    "$log" \
                    "${BIN_PROUTIL_CMD[@]}" \
                    -C load \
                    "$file" \
                    build indexes

                "${BIN_PROUTIL_CMD[@]}" \
                    -C load \
                    "$file" \
                    build indexes \
                    > "$tmp" 2>&1 < /dev/null

            else

                _bin_log_command \
                    "$log" \
                    "${BIN_PROUTIL_CMD[@]}" \
                    -C load \
                    "$file"

                "${BIN_PROUTIL_CMD[@]}" \
                    -C load \
                    "$file" \
                    > "$tmp" 2>&1 < /dev/null
            fi
        fi

        rc=$?

        {
            printf \
                '\n=== load %s <- %s, source tenant %s, target tenant %s (rc=%s)\n' \
                "$tbl" \
                "$file" \
                "$manifest_source_tenant" \
                "$TARGET_TENANT" \
                "$rc"

            cat "$tmp"

            printf '\n'

        } >> "$log"

        cnt="$(
            _bin_load_count "$tmp"
        )"

        rm -f "$tmp"

        if [ $rc -ne 0 ] ; then
            echo \
                "BLOADFAILED table $tbl - proutil rc=$rc - see $log" \
                | tee -a "$log" >&2

            fails=$((fails + 1))
            continue
        fi

        if [[ "$expected" =~ ^[0-9]+$ ]] &&
           [[ "$cnt" =~ ^[0-9]+$ ]] &&
           [ "$expected" != "$cnt" ] ; then

            echo \
                "BLOADVERIFYFAILED table $tbl - loaded $cnt records, dump contained $expected" \
                | tee -a "$log" >&2

            fails=$((fails + 1))
            continue
        fi

        if [ -z "$cnt" ] ; then
            echo \
                "[$(_ts)]   WARNING: unable to parse loaded record count for $tbl" \
                | tee -a "$log"
        fi

        # -------------------------------------------------------------
        # Optional MT index build after load.
        #
        # Always use TARGET_TENANT, never SOURCE_TENANT.
        # -------------------------------------------------------------
        index_failed=0

        if [ "$effective_index_mode" = "after" ] ; then

            if [ "$mt" != "1" ] ; then
                echo \
                    "BLOADFAILED table $tbl - internal index-mode error: mtidxbuild requested for non-MT table" \
                    | tee -a "$log" >&2

                index_failed=1

            elif [ "$TARGET_TENANT" = "ALL" ] ; then

                if [ ! -r "$HERE/tenants.lst" ] ; then
                    echo \
                        "BLOADFAILED table $tbl - missing readable $HERE/tenants.lst for mtidxbuild" \
                        | tee -a "$log" >&2

                    index_failed=1

                else

                    while IFS= read -r tn ||
                          [ -n "$tn" ] ; do

                        tn="${tn%$'\r'}"

                        if [ -z "$tn" ] ; then
                            continue
                        fi

                        case "$tn" in
                            \#*)
                                continue
                                ;;
                        esac

                        echo \
                            "[$(_ts)]   mtidxbuild $tbl tenant $tn"

                        _bin_proutil_prefix target || {
                            index_failed=1
                            break
                        }

                        _bin_log_command \
                            "$log" \
                            "${BIN_PROUTIL_CMD[@]}" \
                            -C mtidxbuild \
                            table \
                            "$tbl" \
                            tenant \
                            "$tn"

                        "${BIN_PROUTIL_CMD[@]}" \
                            -C mtidxbuild \
                            table \
                            "$tbl" \
                            tenant \
                            "$tn" \
                            >> "$log" 2>&1 < /dev/null

                        trc=$?

                        if [ $trc -ne 0 ] ; then
                            echo \
                                "BLOADFAILED table $tbl - mtidxbuild tenant $tn rc=$trc - see $log" \
                                | tee -a "$log" >&2

                            index_failed=1
                        fi

                    done < "$HERE/tenants.lst"
                fi

            else

                tn="$TARGET_TENANT"

                echo \
                    "[$(_ts)]   mtidxbuild $tbl tenant $tn"

                _bin_proutil_prefix target || {
                    index_failed=1
                }

                if [ $index_failed -eq 0 ] ; then

                    _bin_log_command \
                        "$log" \
                        "${BIN_PROUTIL_CMD[@]}" \
                        -C mtidxbuild \
                        table \
                        "$tbl" \
                        tenant \
                        "$tn"

                    "${BIN_PROUTIL_CMD[@]}" \
                        -C mtidxbuild \
                        table \
                        "$tbl" \
                        tenant \
                        "$tn" \
                        >> "$log" 2>&1 < /dev/null

                    trc=$?

                    if [ $trc -ne 0 ] ; then
                        echo \
                            "BLOADFAILED table $tbl - mtidxbuild tenant $tn rc=$trc - see $log" \
                            | tee -a "$log" >&2

                        index_failed=1
                    fi
                fi
            fi
        fi

        if [ $index_failed -ne 0 ] ; then
            fails=$((fails + 1))
            continue
        fi

        echo \
            "[$(_ts)]   loaded $tbl <- $(basename "$file") (${cnt:-?} records, target: $TARGET_TENANT)"

        ok=$((ok + 1))

    done <<< "$TABLES"

    if [ $fails -gt 0 ] ; then
        echo \
            "BLOADFAILED area $AREA: $fails problem(s), $ok table(s) ok - see $log" \
            >&2

        return 1
    fi

    echo \
        "[$(_ts)] binary load of area $AREA completed OK ($ok tables, source: $SOURCE_TENANT, target: $TARGET_TENANT)"

    return 0
}
