#!/bin/bash
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

interrupt() {
    if [ -f "${pidfile}" ]; then
        kill $(cat "${pidfile}")
    fi
}

trap "interrupt" 1 2 3 6 15 EXIT

cd "${SCRIPT_DIR}"

datadir=$(cd $(cat "${SCRIPT_DIR}/.datadir"); pwd)
pidfile="${datadir}/mysql.pid"
sockfile="${datadir}/mysql.sock"
# Unix socket paths are limited to 107 bytes; use a short deterministic path when the data directory is too deep.
if [ ${#sockfile} -gt 107 ]; then
    sockfile="/tmp/mysql-$(id -u)-$(printf '%s' "${datadir}" | cksum | cut -d' ' -f1).sock"
fi
defaultsfile="${datadir}/mysql.conf"
tmpdir="${datadir}/tmp"

mkdir -p "${tmpdir}"

LD_LIBRARY_PATH=./lib
export LD_LIBRARY_PATH

./base/bin/mysqld --defaults-file=${defaultsfile} --basedir=${SCRIPT_DIR}/base --datadir=${datadir} --socket=${sockfile} --tmpdir=${tmpdir} --pid-file=${pidfile} &

# Wait for stdin before exiting.
# Since STDIN is closed when the parent process disconnects, this guarantees MySQL is always killed.
read tmp

