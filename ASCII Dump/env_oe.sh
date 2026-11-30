#!/bin/bash
# =====================================================================
# env_oe.sh - common settings for the sports3000 ASCII dump/load scripts
# Edit the values below, everything else picks them up from here.
# =====================================================================

# OpenEdge 12.8 install directory
export DLC="${DLC:-/usr/dlc}"
export PATH="$DLC/bin:$PATH"

# Connection parameters passed to _progres (the database should be started
# multi-user so several area scripts can run in parallel).
# Self-service example :  -db /db/sports3000/sports3000 -ld sports3000
# Client/server example:  -db sports3000 -H dbhost -S 20000 -ld sports3000
# A SUPER-TENANT user is required (tenants are switched with
# SET-EFFECTIVE-TENANT).  Put credentials in a protected .pf file rather
# than on the command line:  -pf /secure/sports3000.pf   (contains -U / -P)
export DB_CONNECT="-db /db/sports3000/sports3000 -ld sports3000 -S 20000 -H localhost -U tenant1admin@Tenant1 -P tenant1admin"

# Where the .d files go / come from
export DUMP_ROOT="/usr/wrk/dumps/sports3000"
export LOAD_ROOT="${LOAD_ROOT:-$DUMP_ROOT}"

# Log directory (also the working dir, so load_d.p *.e error files land here)
export LOG_DIR="${LOG_DIR:-/usr/wrk/dumps/sports3000_logs}"

# Which tenants to process for multi-tenant tables:
#   ALL            = default tenant + every regular tenant in the database
#   NONE           = default tenant only
#   t1,t2,t3       = default tenant + the named tenants
#export TENANTS="${TENANTS:-ALL}"
#export TENANTS="${TENANTS:-SportsOriginal}"
#export TENANTS="${TENANTS:-Tenant2}"
export TENANTS="${TENANTS:-Tenant1}"

# Codepage passed to prodict/dump_d.p ("" = session -cpstream)
export CODEPAGE="${CODEPAGE:-}"

# Number of area scripts run at once by dump_all.sh / load_all.sh
export PARALLEL="${PARALLEL:-4}"
