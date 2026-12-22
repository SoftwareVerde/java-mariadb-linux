#!/bin/bash
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

if [[ -z "$1" ]]; then
    echo "Data directory parameter required."
    exit 1
fi

mkdir -p "$1" || (echo "Unable to create data directory: ${datadir}" && exit 1)
cd "$1"
datadir=$(pwd)
cd -

echo "Data Directory: ${datadir}"

cd "${SCRIPT_DIR}"

# The packaged binaries link against the bundled libraries, which are not on the default loader path.
LD_LIBRARY_PATH="${SCRIPT_DIR}/lib"
export LD_LIBRARY_PATH

# --no-defaults: ignore the host's option files, whose options may belong to a newer, unrelated server.
./base/scripts/mysql_install_db --no-defaults --auth-root-authentication-method=normal --skip-name-resolve --basedir=${SCRIPT_DIR}/base --datadir=${datadir}

