#!/bin/bash
# =====================================================================
# env_bin.sh - settings for the sports3000 BINARY dump/load scripts
# =====================================================================

# OpenEdge 12.8 install directory
export DLC="${DLC:-/usr/dlc}"
export PATH="$DLC/bin:$PATH"

# Database (full path, no .db) - the database stays RUNNING (multi-user).
export DB_NAME="/usr/wrk/sports3000"

# Extra startup parameters appended to every proutil call.
# Keep credentials in a protected .pf file (-pf) instead of -U/-P on the
# command line.  Do NOT add -i (no-integrity) - the database is online.
export UTIL_OPTS="-U tenant2admin@Tenant2 -P tenant2admin"

# Where the .bd files go / come from
export BIN_ROOT="${BIN_ROOT:-/data/bindumps/sports3000}"
export LOG_DIR="${LOG_DIR:-/data/bindumps/sports3000_logs}"

# How indexes are built after each file is loaded:
#   inline = proutil load <file> build indexes   (default)
#            Indexes of that table are built as part of the load of that file.
#            Works online for every table.  The target table (all tenant
#            partitions for a multi-tenant table) MUST be empty.
#   after  = plain proutil load, then, for multi-tenant tables, an online
#            proutil mtidxbuild per tenant (names in tenants.lst).
#            Non-multi-tenant tables cannot be index-rebuilt online by
#            OpenEdge, so for them use "inline".
export INDEX_MODE="${INDEX_MODE:-inline}"

# Refuse to run unless the database is up in multi-user mode
# (proutil -C holder returns 16).  Set to "no" to allow offline runs.
export REQUIRE_ONLINE="${REQUIRE_ONLINE:-yes}"

# Which tenants to process for multi-tenant tables:
#   ALL            = default tenant + every regular tenant in the database
#   NONE           = default tenant only
#   t1,t2,t3       = default tenant + the named tenants
#export TENANTS="${TENANTS:-ALL}"
export TENANTS="${TENANTS:-SportsOriginal}"
#export TENANTS="${TENANTS:-Tenant2}"
#export TENANTS="${TENANTS:-Tenant1}"

# Number of area scripts run at once by bdump_all.sh / bload_all.sh
export PARALLEL="${PARALLEL:-4}"
