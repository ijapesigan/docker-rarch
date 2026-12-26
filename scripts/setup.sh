#!/bin/bash

set -e

# the V8 R package (a dependency of some CRAN packages) uses a static
# libv8: Arch has no libv8 package
export DOWNLOAD_STATIC_LIBV8=1

if [ -f /run/secrets/GITHUB_PAT ]; then
    GITHUB_PAT=$(cat /run/secrets/GITHUB_PAT)
    export GITHUB_PAT
fi

if [ -n "$GITHUB_PAT" ]; then
    echo "GITHUB_PAT is set (length=$(echo -n "$GITHUB_PAT" | wc -c))"
else
    echo "GITHUB_PAT NOT set"
fi

bash archlinux_sys_pkg.sh
bash littler.sh
bash openmx_sys.sh
bash dynr_sys.sh
bash rproject.sh
bash tinytex.sh
# arrow: take the prebuilt libarrow (NOT_CRAN and LIBARROW_BINARY are
# read by arrow's configure). Its source build fails: the bundled Boost
# does not configure with Arch's CMake
export NOT_CRAN=true
export LIBARROW_BINARY=true
bash install-cran.sh
unset NOT_CRAN LIBARROW_BINARY
bash openmx.sh
bash dynr.sh
bash install-github.sh
bash mpdemo.sh
bash custom.sh
bash check.sh
bash post.sh
